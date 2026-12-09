import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/messaging_socket_client.dart';
import '../../../core/storage/covenant_session_store.dart';
import '../../discovery/presentation/discovery_screen.dart';

enum CovenantMessageStatus { sending, sent, delivered, read }

@immutable
class CovenantMessage {
  const CovenantMessage({required this.id, required this.text, required this.sentAt, required this.isMine, this.status = CovenantMessageStatus.sent});
  final String id;
  final String text;
  final DateTime sentAt;
  final bool isMine;
  final CovenantMessageStatus status;
}

@immutable
class CovenantConversation {
  const CovenantConversation({required this.id, required this.member, required this.updatedAt, this.lastMessage = '', this.unreadCount = 0, this.messages = const [], this.matchId, this.remote = false});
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
  static const _apiBaseUrl = String.fromEnvironment('COVENANT_API_BASE_URL');
  final _session = CovenantSessionStore();
  List<CovenantConversation> _remoteConversations = [];
  bool _loading = false;
  String? _error;

  bool get _remoteMode => widget.conversations.isEmpty && _apiBaseUrl.isNotEmpty;
  List<CovenantConversation> get _conversations =>
      widget.conversations.isNotEmpty ? widget.conversations : _remoteConversations;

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
      updatedAt: DateTime.tryParse(row['updatedAt']?.toString() ?? '') ?? DateTime.now(),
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
    setState(() { _loading = true; _error = null; });
    try {
      final rows = await MessagingApiClient(baseUrl: _apiBaseUrl, sessionStore: _session).getConversations();
      if (!mounted) return;
      setState(() => _remoteConversations = rows.map(_fromJson).toList());
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load conversations. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _loadConversations, child: const Text('Retry')),
        ]),
      ));
    }
    final conversations = _conversations;
    if (conversations.isEmpty) {
      return ListView(padding: const EdgeInsets.all(24), children: const [
        SizedBox(height: 24),
        Icon(Icons.chat_bubble_outline, size: 58, color: CovenantColors.gold),
        SizedBox(height: 16),
        Text('Your conversations', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: CovenantColors.burgundyDark)),
        SizedBox(height: 10),
        Text('Your private conversations will appear here after a mutual match. Start with kindness and respect.',
          textAlign: TextAlign.center, style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
      ]);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(12), itemCount: conversations.length,
      separatorBuilder: (_, __) => const Divider(indent: 76, color: CovenantColors.border),
      itemBuilder: (context, index) {
        final conversation = conversations[index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          leading: CircleAvatar(radius: 27, backgroundColor: CovenantColors.blush,
            backgroundImage: conversation.member.photoUrl == null ? null : NetworkImage(conversation.member.photoUrl!),
            child: conversation.member.photoUrl == null ? const Icon(Icons.person, color: CovenantColors.burgundy) : null),
          title: Text(conversation.member.firstName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(conversation.lastMessage.isEmpty ? 'Say hello' : conversation.lastMessage, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(_timeLabel(conversation.updatedAt), style: const TextStyle(fontSize: 10, color: CovenantColors.muted)),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(conversation: conversation))),
        );
      },
    );
  }
}

String _timeLabel(DateTime time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.conversation});
  final CovenantConversation conversation;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  late final List<CovenantMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = List.of(widget.conversation.messages);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(CovenantMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text, sentAt: DateTime.now(), isMine: true,
        status: CovenantMessageStatus.sending,
      ));
      _controller.clear();
    });
  }

  Future<void> _showSafetyActions() async {
    await showModalBottomSheet<void>(context: context, backgroundColor: CovenantColors.ivory,
      builder: (sheetContext) => SafeArea(child: Wrap(children: [
        ListTile(leading: const Icon(Icons.block, color: CovenantColors.burgundy), title: const Text('Block member'),
          onTap: () { Navigator.pop(sheetContext); _confirmSafety('Block member', 'This will hide this conversation in the prototype. Server-side blocking is not active yet.'); }),
        ListTile(leading: const Icon(Icons.flag_outlined, color: CovenantColors.burgundy), title: const Text('Report member'),
          onTap: () { Navigator.pop(sheetContext); _reportMember(); }),
      ])));
  }

  Future<void> _confirmSafety(String title, String message) async {
    await showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(title), content: Text(message),
      actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close'))],
    ));
  }

  Future<void> _reportMember() async {
    String reason = 'Inappropriate messages';
    await showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setDialogState) => AlertDialog(
      title: const Text('Report member'),
      content: DropdownButtonFormField<String>(
        value: reason,
        items: const ['Inappropriate messages', 'Harassment or threats', 'Suspected scam', 'Fake profile', 'Other']
          .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setDialogState(() => reason = v ?? reason),
        decoration: const InputDecoration(labelText: 'Reason'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () { Navigator.pop(dialogContext); _confirmSafety('Report recorded locally', 'Reason: $reason. Reports are not submitted until the safety backend is connected.'); }, child: const Text('Continue')),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.conversation.member.firstName), actions: [
      IconButton(tooltip: 'Safety options', onPressed: _showSafetyActions, icon: const Icon(Icons.more_vert)),
    ]),
    body: Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        color: CovenantColors.blush, child: const Text('Prototype chat • Messages stay on this device and are not delivered.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: CovenantColors.burgundyDark, fontFamily: 'Arial'))),
      Expanded(child: _messages.isEmpty
        ? const Center(child: Padding(padding: EdgeInsets.all(28), child: Text('Say hello and begin with a thoughtful question.', textAlign: TextAlign.center, style: TextStyle(color: CovenantColors.muted))))
        : ListView.builder(controller: _scrollController, padding: const EdgeInsets.all(14), itemCount: _messages.length,
          itemBuilder: (context, index) => _MessageBubble(message: _messages[index]))),
      SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(10, 8, 10, 10), child: Row(children: [
        IconButton(tooltip: 'Attachments (coming soon)', onPressed: () => _confirmSafety('Attachments', 'Photo and file uploads will be enabled after secure storage and moderation are implemented.'), icon: const Icon(Icons.attach_file, color: CovenantColors.burgundy)),
        Expanded(child: TextField(controller: _controller, minLines: 1, maxLines: 4, textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Write a message', isDense: true))),
        const SizedBox(width: 8),
        IconButton.filled(tooltip: 'Send locally', onPressed: _send, icon: const Icon(Icons.send), style: IconButton.styleFrom(backgroundColor: CovenantColors.burgundy)),
      ]))),
    ]),
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final CovenantMessage message;
  @override
  Widget build(BuildContext context) {
    final color = message.isMine ? CovenantColors.burgundy : CovenantColors.surface;
    return Align(alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .78),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(17),
          border: message.isMine ? null : Border.all(color: CovenantColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(message.text, style: TextStyle(color: message.isMine ? Colors.white : CovenantColors.ink, fontFamily: 'Arial', height: 1.35)),
          const SizedBox(height: 5),
          Text('${_timeLabel(message.sentAt)}${message.isMine ? ' • ${_statusLabel(message.status)}' : ''}',
            style: TextStyle(fontSize: 9, color: message.isMine ? Colors.white70 : CovenantColors.muted)),
        ]),
      ),
    );
  }
}

String _statusLabel(CovenantMessageStatus status) {
  switch (status) {
    case CovenantMessageStatus.sending: return 'Sending locally';
    case CovenantMessageStatus.sent: return 'Sent';
    case CovenantMessageStatus.delivered: return 'Delivered';
    case CovenantMessageStatus.read: return 'Read';
  }
}
