import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stores the short-lived access token outside ordinary app preferences.
class CovenantSessionStore {
  CovenantSessionStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accessTokenKey = 'covenant_access_token';
  final FlutterSecureStorage _storage;

  Future<void> saveAccessToken(String token) async {
    final value = token.trim();
    if (value.isEmpty) {
      throw ArgumentError.value(token, 'token', 'Access token cannot be empty.');
    }
    await _storage.write(key: _accessTokenKey, value: value);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<void> clear() => _storage.delete(key: _accessTokenKey);
}
