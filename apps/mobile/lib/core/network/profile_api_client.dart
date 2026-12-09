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

  Future<void> submitReport({
    required String reportedUserId,
    required String reason,
    String? details,
  }) async {
    final base = Uri.parse(baseUrl);
    final basePath = base.path.endsWith('/') ? base.path.substring(0, base.path.length - 1) : base.path;
    final uri = base.replace(path: '$basePath/api/v1/safety/reports');
    final response = await _http.post(
      uri,
      headers: await _headers(),
      body: jsonEncode({
        'reportedUserId': reportedUserId,
        'reason': reason,
        if (details != null && details.trim().isNotEmpty) 'details': details.trim(),
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Unable to submit this report.')
          : 'Unable to submit this report.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
  }

  Future<Map<String, dynamic>> getSettings() async {
    final response = await _http.get(_uri('settings'), headers: await _headers());
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CovenantApiException('Unable to load account settings.', statusCode: response.statusCode);
    }
    if (decoded is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected settings response.');
    }
    return decoded;
  }

  Future<void> updateSettings({
    required String visibility,
    required bool showOnlineStatus,
    required bool readReceipts,
    required bool likesNotifications,
    required bool matchesNotifications,
    required bool messagesNotifications,
  }) async {
    await _put('settings', {
      'visibility': visibility,
      'showOnlineStatus': showOnlineStatus,
      'readReceipts': readReceipts,
      'likesNotifications': likesNotifications,
      'matchesNotifications': matchesNotifications,
      'messagesNotifications': messagesNotifications,
    });
  }

  Future<void> updateNotificationSettings({
    required bool likesNotifications,
    required bool matchesNotifications,
    required bool messagesNotifications,
  }) async {
    await _put('settings', {
      'likesNotifications': likesNotifications,
      'matchesNotifications': matchesNotifications,
      'messagesNotifications': messagesNotifications,
    });
  }

  Future<List<Map<String, dynamic>>> getBlockedMembers() async {
    final response = await _http.get(
      _uri('blocks'),
      headers: await _headers(),
    );
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CovenantApiException('Unable to load blocked members.', statusCode: response.statusCode);
    }
    if (decoded is! List) throw const CovenantApiException('Unexpected blocked-members response.');
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> blockMember(String blockedUserId, {String? reason}) async {
    final response = await _http.post(
      _uri('blocks'),
      headers: await _headers(),
      body: jsonEncode({
        'blockedUserId': blockedUserId,
        if (reason != null) 'reason': reason,
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Unable to block this member.')
          : 'Unable to block this member.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
  }

  Future<void> unblockMember(String blockedUserId) async {
    final base = Uri.parse(baseUrl);
    final basePath = base.path.endsWith('/') ? base.path.substring(0, base.path.length - 1) : base.path;
    final uri = base.replace(path: '$basePath/api/v1/profile/me/blocks/$blockedUserId');
    final response = await _http.delete(uri, headers: await _headers());
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw CovenantApiException('Unable to unblock this member.', statusCode: response.statusCode);
    }
  }

  void close() => _http.close();
}
