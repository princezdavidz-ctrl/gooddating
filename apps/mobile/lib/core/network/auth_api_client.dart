import 'dart:convert';

import 'package:http/http.dart' as http;

import '../notifications/covenant_push_notifications.dart';
import '../storage/covenant_session_store.dart';
import 'messaging_api_client.dart';

class AuthApiClient {
  AuthApiClient({
    required this.baseUrl,
    required CovenantSessionStore sessionStore,
    http.Client? httpClient,
  })  : _sessionStore = sessionStore,
        _http = httpClient ?? http.Client();

  final String baseUrl;
  final CovenantSessionStore _sessionStore;
  final http.Client _http;

  Uri _uri(String path) {
    final base = Uri.parse(baseUrl);
    return base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/$'), '')}/api/v1/auth/$path',
    );
  }

  Future<Map<String, String>> _authHeaders() async {
    final accessToken = await _sessionStore.readAccessToken();
    if (accessToken == null || accessToken.isEmpty) {
      throw const CovenantApiException('Sign in to manage your account.');
    }
    return {
      'Authorization': 'Bearer $accessToken',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    if (baseUrl.trim().isEmpty) {
      throw const CovenantApiException(
        'Covenant API is not configured. Set COVENANT_API_BASE_URL when building the app.',
      );
    }
    final response = await _http.post(
      _uri(path),
      headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode(body),
    );
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Authentication request failed.')
          : 'Authentication request failed.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected authentication response.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required DateTime dateOfBirth,
  }) {
    return _post('register', {
      'email': email.trim().toLowerCase(),
      'password': password,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'termsAccepted': true,
      'privacyAccepted': true,
    });
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) {
    return _post('login', {
      'email': email.trim().toLowerCase(),
      'password': password,
    });
  }

  Future<Map<String, dynamic>> requestPasswordReset(String email) {
    return _post('password-reset/request', {'email': email.trim().toLowerCase()});
  }

  Future<void> confirmPasswordReset({
    required String challengeId,
    required String code,
    required String newPassword,
  }) async {
    await _post('password-reset/confirm', {
      'challengeId': challengeId,
      'code': code.trim(),
      'newPassword': newPassword,
    });
  }

  Future<Map<String, dynamic>> resendOtp(String challengeId) {
    return _post('resend-otp', {'challengeId': challengeId});
  }

  Future<void> verifyOtp({
    required String challengeId,
    required String code,
  }) async {
    final result = await _post('verify-otp', {
      'challengeId': challengeId,
      'code': code.trim(),
    });
    final accessToken = result['accessToken']?.toString() ?? '';
    final refreshToken = result['refreshToken']?.toString() ?? '';
    if (accessToken.isEmpty || refreshToken.isEmpty) {
      throw const CovenantApiException('The server did not return a valid session.');
    }
    await _sessionStore.saveSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    await covenantPushNotifications.registerCurrentToken();
  }

  Future<bool> restoreSession() async {
    if (baseUrl.trim().isEmpty) return false;
    final accessToken = await _sessionStore.readAccessToken();
    final refreshToken = await _sessionStore.readRefreshToken();
    if (accessToken == null || accessToken.isEmpty) return false;

    Future<http.Response> current(String token) {
      final base = Uri.parse(baseUrl);
      final basePath = base.path.endsWith('/')
          ? base.path.substring(0, base.path.length - 1)
          : base.path;
      return _http.get(
        base.replace(path: '$basePath/api/v1/auth/me'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );
    }

    try {
      var response = await current(accessToken);
      if (response.statusCode == 200) {
        await covenantPushNotifications.registerCurrentToken();
        return true;
      }
      if (response.statusCode != 401 || refreshToken == null || refreshToken.isEmpty) {
        await _sessionStore.clear();
        return false;
      }
      final refreshed = await _post('refresh', {'refreshToken': refreshToken});
      final nextAccess = refreshed['accessToken']?.toString() ?? '';
      final nextRefresh = refreshed['refreshToken']?.toString() ?? '';
      if (nextAccess.isEmpty || nextRefresh.isEmpty) {
        await _sessionStore.clear();
        return false;
      }
      await _sessionStore.saveSession(accessToken: nextAccess, refreshToken: nextRefresh);
      response = await current(nextAccess);
      if (response.statusCode == 200) {
        await covenantPushNotifications.registerCurrentToken();
        return true;
      }
    } on CovenantApiException catch (error) {
      if (error.statusCode != null && error.statusCode! >= 400 && error.statusCode! < 500) {
        await _sessionStore.clear();
        return false;
      }
      return accessToken.isNotEmpty;
    } catch (_) {
      // Preserve the stored session on transient network failures so the app can open offline.
      return accessToken.isNotEmpty;
    }
    await _sessionStore.clear();
    return false;
  }

  Future<void> requestAccountDeletion() async {
    if (baseUrl.trim().isEmpty) {
      throw const CovenantApiException('Covenant API is not configured.');
    }
    await covenantPushNotifications.unregisterCurrentToken();
    final response = await _http.delete(
      _uri('me'),
      headers: await _authHeaders(),
    );
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Unable to request account deletion.')
          : 'Unable to request account deletion.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    await _sessionStore.clear();
  }

  Future<void> logout() async {
    await covenantPushNotifications.unregisterCurrentToken();
    final accessToken = await _sessionStore.readAccessToken();
    final refreshToken = await _sessionStore.readRefreshToken();
    if (accessToken != null && refreshToken != null && baseUrl.trim().isNotEmpty) {
      try {
        await _http.post(
          _uri('logout'),
          headers: {'Authorization': 'Bearer $accessToken', 'Content-Type': 'application/json'},
          body: jsonEncode({'refreshToken': refreshToken}),
        );
      } catch (_) {
        // Local credentials are still cleared if the server cannot be reached.
      }
    }
    await _sessionStore.clear();
  }

  void close() => _http.close();
}
