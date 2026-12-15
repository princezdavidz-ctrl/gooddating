import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/messaging_socket_client.dart';
import '../../../core/network/profile_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';
import '../../discovery/presentation/discovery_screen.dart';

enum CovenantMessageStatus { sending, sent, delivered, read }

@immutable
class CovenantMessage {
  const CovenantMessage(
      {required this.id,
      required this.text,
      required this.sentAt,
      required this.isMine,
      this.status = CovenantMessageStatus.sent});
  final String id;
  final String text;
  final DateTime sentAt;
  final bool isMine;
  final CovenantMessageStatus status;
}

@immutable
class CovenantConversation {
  const CovenantConversation(
      {required this.id,
      required this.member,
      required this.updatedAt,
      this.lastMessage = '',
      this.unreadCount = 0,
      this.messages = const [],
      this.matchId,
      this.remote = false});
  final String id;
  final String? matchId;
  final bool remote;
  final CovenantMemberProfile member;
  final DateTime updatedAt;
  final String lastMessage;
  final int unreadCount;
  final List<CovenantMessage> messages;
}

class ConversationsScreen extends StatefulWidget {
  const ConversationsScreen({super.key, this.conversations = const []});
  final List<CovenantConversation> conversations;

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();
  List<CovenantConversation> _remoteConversations = [];
  bool _loading = false;
  String? _error;

  bool get _remoteMode =>
      widget.conversations.isEmpty && _apiBaseUrl.isNotEmpty;
  List<CovenantConversation> get _conversations =>
      widget.conversations.isNotEmpty
          ? widget.conversations
          : _remoteConversations;

  @override
  void initState() {
    super.initState();
    if (_remoteMode) _loadConversations();
  }

  CovenantConversation _fromJson(Map<String, dynamic> row) {
    final member = row['member'] as Map<String, dynamic>? ?? {};
    final fullName = member['fullName']?.toString().trim() ?? 'Covenant member';
    final latest = row['latestMessage'] as Map<String, dynamic>?;
    return CovenantConversation(
      id: row['id']?.toString() ?? '',
      matchId: row['matchId']?.toString(),
      remote: true,
      updatedAt: DateTime.tryParse(row['updatedAt']?.toString() ?? '') ??
          DateTime.now(),
      lastMessage: latest?['body']?.toString() ?? '',
      member: CovenantMemberProfile(
        id: member['id']?.toString() ?? '',
        firstName: fullName.split(RegExp(r'\s+')).first,
        age: 18,
        city: member['city']?.toString() ?? '',
        denomination: 'Christian',
        bio: '',
        faithValues: const [],
      ),
    );
  }

  Future<void> _loadConversations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows =
          await MessagingApiClient(baseUrl: _apiBaseUrl, sessionStore: _session)
              .getConversations();
      if (!mounted) return;
      setState(() => _remoteConversations = rows.map(_fromJson).toList());
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error =
            'Could not load conversations. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(
              onPressed: _loadConversations, child: const Text('Retry')),
        ]),
      ));
    }
    final conversations = _conversations;
    if (conversations.isEmpty) {
      return ListView(padding: const EdgeInsets.all(24), children: const [
        SizedBox(height: 24),
        Icon(Icons.chat_bubble_outline, size: 58, color: CovenantColors.gold),
        SizedBox(height: 16),
        Text('Your conversations',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: CovenantColors.burgundyDark)),
        SizedBox(height: 10),
        Text(
            'Your private conversations will appear here after a mutual match. Start with kindness and respect.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
      ]);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: conversations.length,
      separatorBuilder: (_, __) =>
          const Divider(indent: 76, color: CovenantColors.border),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        return ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          leading: CircleAvatar(
              radius: 27,
              backgroundColor: CovenantColors.blush,
              backgroundImage: conversation.member.photoUrl == null
                  ? null
                  : NetworkImage(conversation.member.photoUrl!),
              child: conversation.member.photoUrl == null
                  ? const Icon(Icons.person, color: CovenantColors.burgundy)
                  : null),
          title: Text(conversation.member.firstName,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
              conversation.lastMessage.isEmpty
                  ? 'Say hello'
                  : conversation.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          trailing: Text(_timeLabel(conversation.updatedAt),
              style:
                  const TextStyle(fontSize: 10, color: CovenantColors.muted)),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ChatScreen(conversation: conversation))),
        );
      },
    );
  }
}

String _timeLabel(DateTime time) =>
    '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversation});
  final CovenantConversation conversation;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _session = CovenantSessionStore();
  late final List<CovenantMessage> _messages;
  MessagingApiClient? _api;
  MessagingSocketClient? _socket;
  String? _currentUserId;
  bool _loading = false;
  String? _remoteError;

  bool get _remote => widget.conversation.remote;

  @override
  void initState() {
    super.initState();
    _messages = List.of(widget.conversation.messages);
    if (_remote) _initializeRemote();
  }

  Future<void> _initializeRemote() async {
    setState(() {
      _loading = true;
      _remoteError = null;
    });
    try {
      _api = MessagingApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      final account = await _api!.getCurrentUser();
      _currentUserId = account['id']?.toString();
      if (_currentUserId == null || _currentUserId!.isEmpty) {
        throw const CovenantApiException(
            'Your account session could not be verified.');
      }
      final result = await _api!.getMessages(widget.conversation.id);
      final rows = (result['items'] as List<dynamic>? ?? []);
      final loaded = rows
          .map((row) => _messageFromJson(row as Map<String, dynamic>))
          .toList();
      if (!mounted) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(loaded);
      });
      await _api!.markRead(widget.conversation.id);
      _socket =
          MessagingSocketClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      _socket!.on('message:new', _handleNewMessage);
      _socket!.on('message:delivered', _handleDelivered);
      _socket!.on('message:read', _handleRead);
      await _socket!.connect();
      _socket!.on(
          'connect', (_) => _socket!.joinConversation(widget.conversation.id));
      _socket!.joinConversation(widget.conversation.id);
      _socket!.markDelivered(widget.conversation.id);
      _socket!.markRead(widget.conversation.id);
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _remoteError = error.message);
    } catch (error) {
      if (mounted)
        setState(() => _remoteError =
            'Secure messaging could not connect. Check your network and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  CovenantMessage _messageFromJson(Map<String, dynamic> row) {
    final senderId = row['senderId']?.toString();
    final isMine = senderId == _currentUserId;
    final status = row['readAt'] != null
        ? CovenantMessageStatus.read
        : row['deliveredAt'] != null
            ? CovenantMessageStatus.delivered
            : CovenantMessageStatus.sent;
    return CovenantMessage(
      id: row['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      text: row['body']?.toString() ?? '',
      sentAt: DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isMine: isMine,
      status: status,
    );
  }

  void _handleNewMessage(dynamic payload) {
    if (payload is! Map) return;
    final row = Map<String, dynamic>.from(payload);
    final incoming = _messageFromJson(row);
    if (!mounted || _messages.any((message) => message.id == incoming.id))
      return;
    setState(() {
      final pendingIndex = _messages.indexWhere((message) =>
          message.isMine &&
          message.status == CovenantMessageStatus.sending &&
          message.text == incoming.text);
      if (incoming.isMine && pendingIndex >= 0) {
        _messages[pendingIndex] = incoming;
      } else {
        _messages.add(incoming);
      }
    });
    if (!incoming.isMine) {
      _socket?.markDelivered(widget.conversation.id);
      _socket?.markRead(widget.conversation.id);
    }
  }

  void _handleDelivered(dynamic payload) {
    if (payload is! Map || payload['recipientId']?.toString() == _currentUserId)
      return;
    if (!mounted) return;
    setState(() {
      for (var i = 0; i < _messages.length; i++) {
        final message = _messages[i];
        if (message.isMine && message.status == CovenantMessageStatus.sent) {
          _messages[i] = CovenantMessage(
            id: message.id,
            text: message.text,
            sentAt: message.sentAt,
            isMine: true,
            status: CovenantMessageStatus.delivered,
          );
        }
      }
    });
  }

  void _handleRead(dynamic payload) {
    if (payload is! Map || payload['readerId']?.toString() == _currentUserId)
      return;
    if (!mounted) return;
    setState(() {
      for (var i = 0; i < _messages.length; i++) {
        final message = _messages[i];
        if (message.isMine) {
          _messages[i] = CovenantMessage(
            id: message.id,
            text: message.text,
            sentAt: message.sentAt,
            isMine: true,
            status: CovenantMessageStatus.read,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _socket?.disconnect();
    _api?.close();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (_remote) {
      if (_socket?.isConnected != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Messaging is reconnecting. Please try again shortly.')),
        );
        return;
      }
      setState(() {
        _messages.add(CovenantMessage(
          id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
          text: text,
          sentAt: DateTime.now(),
          isMine: true,
          status: CovenantMessageStatus.sending,
        ));
        _controller.clear();
      });
      _socket!.sendMessage(widget.conversation.id, text);
      return;
    }
    setState(() {
      _messages.add(CovenantMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text,
        sentAt: DateTime.now(),
        isMine: true,
        status: CovenantMessageStatus.sending,
      ));
      _controller.clear();
    });
  }

  Future<void> _showSafetyActions() async {
    await showModalBottomSheet<void>(
        context: context,
        backgroundColor: CovenantColors.ivory,
        builder: (sheetContext) => SafeArea(
                child: Wrap(children: [
              ListTile(
                  leading:
                      const Icon(Icons.block, color: CovenantColors.burgundy),
                  title: const Text('Block member'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _blockMember();
                  }),
              ListTile(
                  leading: const Icon(Icons.flag_outlined,
                      color: CovenantColors.burgundy),
                  title: const Text('Report member'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _reportMember();
                  }),
            ])));
  }

  Future<void> _blockMember() async {
    if (!_remote) {
      await _confirmSafety('Block member',
          'Blocking is available when this conversation is connected to your account.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Block this member?'),
        content: const Text(
            'They will no longer appear in discovery or be able to message you through this match.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Block member')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      final api =
          ProfileApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      await api.blockMember(widget.conversation.member.id,
          reason: 'Blocked from conversation');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Member blocked.')));
      Navigator.pop(context);
    } on CovenantApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not block this member. Please try again.')),
        );
    }
  }

  Future<void> _confirmSafety(String title, String message) async {
    await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: Text(title),
              content: Text(message),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Close'))
              ],
            ));
  }

  Future<void> _reportMember() async {
    if (!_remote) {
      await _confirmSafety('Report member',
          'Reporting is available when this conversation is connected to your account.');
      return;
    }
    var reason = 'HARASSMENT';
    final details = TextEditingController();
    final report = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
                title: const Text('Report member'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  DropdownButtonFormField<String>(
                    value: reason,
                    items: const [
                      DropdownMenuItem(
                          value: 'HARASSMENT',
                          child: Text('Harassment or threats')),
                      DropdownMenuItem(
                          value: 'SCAM',
                          child: Text('Scam or financial request')),
                      DropdownMenuItem(
                          value: 'FAKE_PROFILE',
                          child: Text('Fake or impersonated profile')),
                      DropdownMenuItem(
                          value: 'INAPPROPRIATE_CONTENT',
                          child: Text('Inappropriate content')),
                      DropdownMenuItem(value: 'OTHER', child: Text('Other')),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => reason = value ?? reason),
                    decoration: const InputDecoration(labelText: 'Reason'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: details,
                    maxLength: 1000,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Additional details (optional)'),
                  ),
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Cancel')),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext,
                        {'reason': reason, 'details': details.text}),
                    child: const Text('Submit report'),
                  ),
                ],
              )),
    );
    final reportDetails = details.text;
    details.dispose();
    if (report == null) return;
    try {
      final api =
          ProfileApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      await api.submitReport(
        reportedUserId: widget.conversation.member.id,
        reason: report['reason']!,
        details: reportDetails,
      );
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Report submitted and recorded. Thank you for helping keep Covenant safe.')),
        );
    } on CovenantApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not submit your report. Please try again.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            AppBar(title: Text(widget.conversation.member.firstName), actions: [
          IconButton(
              tooltip: 'Safety options',
              onPressed: _showSafetyActions,
              icon: const Icon(Icons.more_vert)),
        ]),
        body: Column(children: [
          if (!_remote)
            Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                color: CovenantColors.blush,
                child: const Text(
                    'Prototype chat • Messages stay on this device and are not delivered.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 11,
                        color: CovenantColors.burgundyDark,
                        fontFamily: 'Arial'))),
          if (_loading) const LinearProgressIndicator(),
          if (_remoteError != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                Text(_remoteError!, textAlign: TextAlign.center),
                TextButton(
                    onPressed: _initializeRemote,
                    child: const Text('Reconnect')),
              ]),
            ),
          Expanded(
              child: _messages.isEmpty
                  ? const Center(
                      child: Padding(
                          padding: EdgeInsets.all(28),
                          child: Text(
                              'Say hello and begin with a thoughtful question.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: CovenantColors.muted))))
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(14),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) =>
                          _MessageBubble(message: _messages[index]))),
          SafeArea(
              top: false,
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Row(children: [
                    IconButton(
                        tooltip: 'Attachments (coming soon)',
                        onPressed: () => _confirmSafety('Attachments',
                            'Photo and file uploads will be enabled after secure storage and moderation are implemented.'),
                        icon: const Icon(Icons.attach_file,
                            color: CovenantColors.burgundy)),
                    Expanded(
                        child: TextField(
                            controller: _controller,
                            minLines: 1,
                            maxLines: 4,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                                hintText: 'Write a message', isDense: true))),
                    const SizedBox(width: 8),
                    IconButton.filled(
                        tooltip: 'Send message',
                        onPressed: _send,
                        icon: const Icon(Icons.send),
                        style: IconButton.styleFrom(
                            backgroundColor: CovenantColors.burgundy)),
                  ]))),
        ]),
      );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final CovenantMessage message;
  @override
  Widget build(BuildContext context) {
    final color =
        message.isMine ? CovenantColors.burgundy : CovenantColors.surface;
    return Align(
      alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(17),
            border: message.isMine
                ? null
                : Border.all(color: CovenantColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(message.text,
              style: TextStyle(
                  color: message.isMine ? Colors.white : CovenantColors.ink,
                  fontFamily: 'Arial',
                  height: 1.35)),
          const SizedBox(height: 5),
          Text(
              '${_timeLabel(message.sentAt)}${message.isMine ? ' • ${_statusLabel(message.status)}' : ''}',
              style: TextStyle(
                  fontSize: 9,
                  color:
                      message.isMine ? Colors.white70 : CovenantColors.muted)),
        ]),
      ),
    );
  }
}

String _statusLabel(CovenantMessageStatus status) {
  switch (status) {
    case CovenantMessageStatus.sending:
      return 'Sending locally';
    case CovenantMessageStatus.sent:
      return 'Sent';
    case CovenantMessageStatus.delivered:
      return 'Delivered';
    case CovenantMessageStatus.read:
      return 'Read';
  }
}
