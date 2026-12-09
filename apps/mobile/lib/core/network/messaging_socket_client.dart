import 'dart:async';

import 'package:socket_io_client/socket_io_client.dart' as io;

import '../storage/covenant_session_store.dart';

class MessagingSocketClient {
  MessagingSocketClient({
    required this.baseUrl,
    required CovenantSessionStore sessionStore,
  }) : _sessionStore = sessionStore;

  final String baseUrl;
  final CovenantSessionStore _sessionStore;
  io.Socket? _socket;

  bool get isConnected => _socket?.connected ?? false;

  Future<void> connect() async {
    final token = await _sessionStore.readAccessToken();
    if (token == null || token.isEmpty) {
      throw StateError('Sign in to Covenant before connecting to messaging.');
    }
    disconnect();
    final socketUri = Uri.parse(baseUrl);
    final socket = io.io(
      '${socketUri.origin}/messaging',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .disableAutoConnect()
          .enableReconnection()
          .build(),
    );
    _socket = socket;
    final connected = Completer<void>();
    socket.once('connect', (_) {
      if (!connected.isCompleted) connected.complete();
    });
    socket.once('connect_error', (error) {
      if (!connected.isCompleted) {
        connected.completeError(StateError('Messaging connection failed: $error'));
      }
    });
    socket.connect();
    await connected.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () => throw TimeoutException('Messaging connection timed out.'),
    );
  }

  void joinConversation(String conversationId) {
    _socket?.emit('conversation:join', {'conversationId': conversationId});
  }

  void sendMessage(String conversationId, String body) {
    _socket?.emit('message:send', {
      'conversationId': conversationId,
      'body': body,
    });
  }

  void markDelivered(String conversationId) {
    _socket?.emit('message:delivered', {'conversationId': conversationId});
  }

  void markRead(String conversationId) {
    _socket?.emit('message:read', {'conversationId': conversationId});
  }

  void on(String event, Function(dynamic) callback) {
    _socket?.on(event, callback);
  }

  void off(String event) {
    _socket?.off(event);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
