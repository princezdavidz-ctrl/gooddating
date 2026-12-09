import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/covenant_session_store.dart';
import 'messaging_api_client.dart';

class ProfileApiClient {
  ProfileApiClient({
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
      path: '${base.path.replaceFirst(RegExp(r'/$'), '')}/api/v1/profile/me/$path',
    );
  }

  Future<Map<String, String>> _headers() async {
    final token = await _sessionStore.readAccessToken();
    if (baseUrl.trim().isEmpty || token == null || token.isEmpty) {
      throw const CovenantApiException('Sign in to Covenant to save your profile.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<Map<String, dynamic>> _put(String path, Map<String, dynamic> body) async {
    final response = await _http.put(
      _uri(path),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Unable to save your profile.')
          : 'Unable to save your profile.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected profile response.');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _http.get(_uri(''), headers: await _headers());
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Unable to load your profile.')
          : 'Unable to load your profile.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected profile response.');
    }
    return decoded;
  }

  Future<void> savePersonal({
    required String fullName,
    required String gender,
    required String city,
    required String bio,
  }) async {
    await _put('', {
      'fullName': fullName.trim(),
      'gender': gender,
      'city': city.trim(),
      'bio': bio.trim(),
    });
  }

  Future<void> saveFaith({
    required String denomination,
    required String churchAttendance,
    required List<String> faithValues,
  }) async {
    await _put('faith', {
      'denomination': denomination,
      'churchAttendance': churchAttendance,
      'faithValues': faithValues,
    });
  }

  Future<void> savePreferences({
    required int minimumAge,
    required int maximumAge,
    required String locationScope,
    required bool allowLongDistance,
    required int maximumDistanceKm,
    required String educationPreference,
    required List<String> denominations,
    required List<String> faithValues,
    required String relationshipIntent,
    required String marriageTimeline,
    required String churchImportance,
  }) async {
    await _put('preferences', {
      'minimumAge': minimumAge,
      'maximumAge': maximumAge,
      'locationScope': locationScope,
      'allowLongDistance': allowLongDistance,
      'maximumDistanceKm': maximumDistanceKm,
      'educationPreference': educationPreference,
      'denominations': denominations,
      'faithValues': faithValues,
      'relationshipIntent': relationshipIntent,
      'marriageTimeline': marriageTimeline,
      'churchImportance': churchImportance,
    });
  }

  void close() => _http.close();
}
