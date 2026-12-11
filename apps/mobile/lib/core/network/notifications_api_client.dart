import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/covenant_session_store.dart';
import 'messaging_api_client.dart';

class NotificationsApiClient {
  NotificationsApiClient({
    required this.baseUrl,
    required CovenantSessionStore sessionStore,
    http.Client? httpClient,
  })  : _sessionStore = sessionStore,
        _http = httpClient ?? http.Client();

  final String baseUrl;
  final CovenantSessionStore _sessionStore;
  final http.Client _http;

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(baseUrl);
    final basePath = base.path.endsWith('/') ? base.path.substring(0, base.path.length - 1) : base.path;
    return base.replace(path: '$basePath/api/v1/$path', queryParameters: query);
  }

  Future<Map<String, String>> _headers() async {
    final token = await _sessionStore.readAccessToken();
    if (token == null || token.isEmpty) {
      throw const CovenantApiException('Sign in to view your notifications.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  Future<dynamic> _request(String method, String path) async {
    final headers = await _headers();
    final uri = _uri(path);
    final response = method == 'PATCH'
        ? await _http.patch(uri, headers: headers, body: jsonEncode({}))
        : await _http.get(uri, headers: headers);
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Notification request failed.')
          : 'Notification request failed.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    return decoded;
  }

  Future<Map<String, dynamic>> getNotifications({int limit = 50}) async {
    final headers = await _headers();
    final response = await _http.get(_uri('notifications', {'limit': '$limit'}), headers: headers);
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CovenantApiException('Unable to load notifications.', statusCode: response.statusCode);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected notifications response.');
    }
    return decoded;
  }

  Future<void> markRead(String id) async {
    await _request('PATCH', 'notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _request('PATCH', 'notifications/read-all');
  }

  Future<void> registerDeviceToken(String token) async {
    await _deviceTokenRequest('POST', token);
  }

  Future<void> unregisterDeviceToken(String token) async {
    await _deviceTokenRequest('DELETE', token);
  }

  Future<void> _deviceTokenRequest(String method, String token) async {
    final normalizedToken = token.trim();
    if (normalizedToken.isEmpty) {
      throw const CovenantApiException('A device token is required.');
    }

    final headers = await _headers();
    final uri = _uri('notifications/device-tokens');
    final response = method == 'POST'
        ? await _http.post(
            uri,
            headers: headers,
            body: jsonEncode({'token': normalizedToken}),
          )
        : await _http.delete(
            uri,
            headers: headers,
            body: jsonEncode({'token': normalizedToken}),
          );

    final dynamic decoded =
        response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ??
              'Unable to update this device registration.')
          : 'Unable to update this device registration.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
  }

  void close() => _http.close();
}
