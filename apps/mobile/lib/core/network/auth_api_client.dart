import 'dart:convert';

import 'package:http/http.dart' as http;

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
  }

  void close() => _http.close();
}
