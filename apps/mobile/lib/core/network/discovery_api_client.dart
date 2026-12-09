import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/covenant_session_store.dart';
import 'messaging_api_client.dart';

class DiscoveryApiClient {
  DiscoveryApiClient({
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
    return base.replace(
      path: '${base.path.replaceFirst(RegExp(r'/$'), '')}/api/v1/$path',
      queryParameters: query,
    );
  }

  Future<Map<String, String>> _headers() async {
    final token = await _sessionStore.readAccessToken();
    if (baseUrl.trim().isEmpty || token == null || token.isEmpty) {
      throw const CovenantApiException('Sign in to Covenant to discover members.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<dynamic> _request(String method, String path, {Map<String, String>? query, Map<String, dynamic>? body}) async {
    final headers = await _headers();
    final uri = _uri(path, query);
    final response = method == 'POST'
        ? await _http.post(uri, headers: headers, body: jsonEncode(body ?? {}))
        : await _http.get(uri, headers: headers);
    final dynamic decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Discovery request failed.')
          : 'Discovery request failed.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    return decoded;
  }

  Future<List<Map<String, dynamic>>> getProfiles({int limit = 20, int offset = 0}) async {
    final result = await _request(
      'GET',
      'discovery',
      query: {'limit': '$limit', 'offset': '$offset'},
    );
    if (result is! Map<String, dynamic> || result['items'] is! List) {
      throw const CovenantApiException('Unexpected discovery response.');
    }
    return (result['items'] as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> swipe({
    required String targetUserId,
    required String action,
  }) async {
    final result = await _request(
      'POST',
      'discovery/swipes',
      body: {'targetUserId': targetUserId, 'action': action},
    );
    if (result is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected swipe response.');
    }
    return result;
  }

  Future<List<Map<String, dynamic>>> getMatches() async {
    final result = await _request('GET', 'matches');
    if (result is! List) throw const CovenantApiException('Unexpected matches response.');
    return result.cast<Map<String, dynamic>>();
  }

  void close() => _http.close();
}
