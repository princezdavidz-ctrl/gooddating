import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores backend-issued session credentials in platform secure storage.
class CovenantSessionStore {
  CovenantSessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'covenant_access_token';
  static const _refreshTokenKey = 'covenant_refresh_token';
  final FlutterSecureStorage _storage;

  Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
  }) async {
    final access = accessToken.trim();
    final refresh = refreshToken.trim();
    if (access.isEmpty || refresh.isEmpty) {
      throw ArgumentError('Both access and refresh tokens are required.');
    }
    await _storage.write(key: _accessTokenKey, value: access);
    await _storage.write(key: _refreshTokenKey, value: refresh);
  }

  Future<void> saveAccessToken(String token) async {
    final value = token.trim();
    if (value.isEmpty) {
      throw ArgumentError.value(token, 'token', 'Access token cannot be empty.');
    }
    await _storage.write(key: _accessTokenKey, value: value);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);
  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }
}
