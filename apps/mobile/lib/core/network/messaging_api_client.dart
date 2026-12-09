import 'dart:convert';

import 'package:http/http.dart' as http;

import '../storage/covenant_session_store.dart';

class CovenantApiException implements Exception {
  const CovenantApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class MessagingApiClient {
  MessagingApiClient({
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
    if (token == null || token.isEmpty) {
      throw const CovenantApiException('Sign in to Covenant to access messages.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final headers = await _headers();
    final uri = _uri(path, query);
    late http.Response response;
    switch (method) {
      case 'GET':
        response = await _http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await _http.post(uri, headers: headers, body: jsonEncode(body));
        break;
      case 'PATCH':
        response = await _http.patch(uri, headers: headers, body: jsonEncode(body ?? {}));
        break;
      default:
        throw ArgumentError.value(method, 'method');
    }
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic>
          ? (decoded['message']?.toString() ?? 'Messaging request failed.')
          : 'Messaging request failed.';
      throw CovenantApiException(message, statusCode: response.statusCode);
    }
    return decoded;
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final data = await _request('GET', 'auth/me');
    if (data is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected account response.');
    }
    return data;
  }

  Future<Map<String, dynamic>> openConversationFromMatch(String matchId) async {
    final data = await _request('POST', 'conversations/from-match/$matchId', body: {});
    if (data is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected conversation response.');
    }
    return data;
  }

  Future<List<Map<String, dynamic>>> getConversations() async {
    final data = await _request('GET', 'conversations');
    if (data is! List) throw const CovenantApiException('Unexpected conversations response.');
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getMessages(
    String conversationId, {
    int limit = 50,
    DateTime? before,
  }) async {
    final data = await _request(
      'GET',
      'conversations/$conversationId/messages',
      query: {
        'limit': '$limit',
        if (before != null) 'before': before.toUtc().toIso8601String(),
      },
    );
    if (data is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected messages response.');
    }
    return data;
  }

  Future<Map<String, dynamic>> sendMessage(String conversationId, String body) async {
    final data = await _request(
      'POST',
      'conversations/$conversationId/messages',
      body: {'body': body},
    );
    if (data is! Map<String, dynamic>) {
      throw const CovenantApiException('Unexpected sent-message response.');
    }
    return data;
  }

  Future<void> markRead(String conversationId) async {
    await _request('PATCH', 'conversations/$conversationId/read');
  }

  void close() => _http.close();
}
