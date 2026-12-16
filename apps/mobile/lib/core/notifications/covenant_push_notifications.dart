import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/covenant_session_store.dart';

/// Registers this installation's FCM token against the authenticated member.
class CovenantPushNotifications {
  CovenantPushNotifications({
    FirebaseMessaging? messaging,
    CovenantSessionStore? sessionStore,
    http.Client? httpClient,
  })  : _messaging = messaging,
        _sessionStore = sessionStore ?? CovenantSessionStore(),
        _http = httpClient ?? http.Client();

  static const _baseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );

  FirebaseMessaging? _messaging;
  FirebaseMessaging get _firebaseMessaging => _messaging ??= FirebaseMessaging.instance;
  final CovenantSessionStore _sessionStore;
  final http.Client _http;
  StreamSubscription<String>? _tokenSubscription;

  Future<void> initialize() async {
    _tokenSubscription ??= _firebaseMessaging.onTokenRefresh.listen((token) {
      _registerToken(token);
    });
    await registerCurrentToken();
  }

  Future<void> registerCurrentToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      if (token != null && token.isNotEmpty) await _registerToken(token);
    } catch (error) {
      debugPrint('Covenant push token registration deferred: $error');
    }
  }

  Future<void> _registerToken(String token) async {
    try {
      final accessToken = await _sessionStore.readAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;
      final response = await _http.post(
        Uri.parse('$_baseUrl/api/v1/notifications/device-tokens'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'token': token}),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        debugPrint('Covenant push token registration failed: HTTP ${response.statusCode}');
      }
    } catch (error) {
      debugPrint('Covenant push token registration deferred: $error');
    }
  }

  Future<void> unregisterCurrentToken() async {
    try {
      final accessToken = await _sessionStore.readAccessToken();
      final token = await _messaging.getToken();
      if (accessToken == null || accessToken.isEmpty || token == null || token.isEmpty) return;
      await _http.delete(
        Uri.parse('$_baseUrl/api/v1/notifications/device-tokens'),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'token': token}),
      );
    } catch (error) {
      debugPrint('Covenant push token revocation deferred: $error');
    }
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
    _http.close();
  }
}

final covenantPushNotifications = CovenantPushNotifications();
