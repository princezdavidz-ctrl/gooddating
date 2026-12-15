import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/notifications_api_client.dart';
import '../../../core/network/profile_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';

enum CovenantNotificationType { match, message, like, system }

class CovenantNotification {
  const CovenantNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.read = false,
  });

  final String id;
  final String title;
  final String message;
  final CovenantNotificationType type;
  final DateTime createdAt;
  final bool read;
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.initialNotifications = const []});
  final List<CovenantNotification> initialNotifications;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();
  late List<CovenantNotification> _items;
  List<CovenantNotification> _remoteItems = [];
  bool _loading = false;
  String? _loadError;
  CovenantNotificationType? _filter;
  bool _matches = true;
  bool _messages = true;
  bool _likes = true;
  bool _system = true;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.initialNotifications);
    if (widget.initialNotifications.isEmpty && _apiBaseUrl.isNotEmpty)
      _loadNotifications();
  }

  bool get _remoteMode =>
      widget.initialNotifications.isEmpty && _apiBaseUrl.isNotEmpty;
  List<CovenantNotification> get _allItems =>
      widget.initialNotifications.isNotEmpty ? _items : _remoteItems;

  CovenantNotification _fromJson(Map<String, dynamic> row) {
    final type = switch (row['type']?.toString()) {
      'MATCH' => CovenantNotificationType.match,
      'MESSAGE' => CovenantNotificationType.message,
      'LIKE' => CovenantNotificationType.like,
      _ => CovenantNotificationType.system,
    };
    return CovenantNotification(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? 'Covenant update',
      message: row['body']?.toString() ?? '',
      type: type,
      createdAt: DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      read: row['readAt'] != null,
    );
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    final api =
        NotificationsApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
    try {
      final result = await api.getNotifications();
      if (!mounted) return;
      final rows = result['items'] as List<dynamic>? ?? [];
      setState(() => _remoteItems =
          rows.map((row) => _fromJson(row as Map<String, dynamic>)).toList());
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _loadError = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _loadError =
            'Could not load notifications. Check your connection and try again.');
    } finally {
      api.close();
      if (mounted) setState(() => _loading = false);
    }
  }

  List<CovenantNotification> get _filtered => _allItems
      .where((notification) => _filter == null || notification.type == _filter)
      .toList();

  IconData _icon(CovenantNotificationType type) => switch (type) {
        CovenantNotificationType.match => Icons.favorite,
        CovenantNotificationType.message => Icons.chat_bubble,
        CovenantNotificationType.like => Icons.favorite_border,
        CovenantNotificationType.system => Icons.notifications,
      };

  Future<void> _markRead(String id) async {
    if (_remoteMode) {
      final api =
          NotificationsApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      try {
        await api.markRead(id);
      } on CovenantApiException catch (error) {
        if (mounted)
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        return;
      } finally {
        api.close();
      }
    }
    setState(() {
      if (_remoteMode) {
        _remoteItems = _remoteItems
            .map((n) => n.id == id
                ? CovenantNotification(
                    id: n.id,
                    title: n.title,
                    message: n.message,
                    type: n.type,
                    createdAt: n.createdAt,
                    read: true)
                : n)
            .toList();
      } else {
        _items = _items
            .map((n) => n.id == id
                ? CovenantNotification(
                    id: n.id,
                    title: n.title,
                    message: n.message,
                    type: n.type,
                    createdAt: n.createdAt,
                    read: true,
                  )
                : n)
            .toList();
      }
    });
  }

  Future<void> _markAll() async {
    if (_remoteMode) {
      final api =
          NotificationsApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      try {
        await api.markAllRead();
      } on CovenantApiException catch (error) {
        if (mounted)
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
        return;
      } finally {
        api.close();
      }
    }
    setState(() {
      if (_remoteMode) {
        _remoteItems = _remoteItems
            .map((n) => CovenantNotification(
                id: n.id,
                title: n.title,
                message: n.message,
                type: n.type,
                createdAt: n.createdAt,
                read: true))
            .toList();
      } else {
        _items = _items
            .map((n) => CovenantNotification(
                  id: n.id,
                  title: n.title,
                  message: n.message,
                  type: n.type,
                  createdAt: n.createdAt,
                  read: true,
                ))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = _allItems.where((n) => !n.read).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Notification settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _NotificationSettings(
                  matches: _matches,
                  messages: _messages,
                  likes: _likes,
                  system: _system,
                  onChanged: (matches, messages, likes, system) {
                    setState(() {
                      _matches = matches;
                      _messages = messages;
                      _likes = likes;
                      _system = system;
                    });
                  },
                ),
              ),
            ),
          ),
          if (unread > 0)
            TextButton(onPressed: _markAll, child: const Text('Read all')),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(_loadError!, textAlign: TextAlign.center),
                        TextButton(
                            onPressed: _loadNotifications,
                            child: const Text('Retry'))
                      ])))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          _FilterChip(
                              label: 'All',
                              selected: _filter == null,
                              onTap: () => setState(() => _filter = null)),
                          _FilterChip(
                              label: 'Matches',
                              selected:
                                  _filter == CovenantNotificationType.match,
                              onTap: () => setState(() =>
                                  _filter = CovenantNotificationType.match)),
                          _FilterChip(
                              label: 'Messages',
                              selected:
                                  _filter == CovenantNotificationType.message,
                              onTap: () => setState(() =>
                                  _filter = CovenantNotificationType.message)),
                          _FilterChip(
                              label: 'Likes',
                              selected:
                                  _filter == CovenantNotificationType.like,
                              onTap: () => setState(() =>
                                  _filter = CovenantNotificationType.like)),
                          _FilterChip(
                              label: 'Updates',
                              selected:
                                  _filter == CovenantNotificationType.system,
                              onTap: () => setState(() =>
                                  _filter = CovenantNotificationType.system)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _filtered.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(28),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.notifications_none_rounded,
                                        size: 56, color: CovenantColors.gold),
                                    const SizedBox(height: 14),
                                    Text('You’re all caught up',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'New matches, messages and updates will appear here.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: CovenantColors.muted),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _filtered.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final notification = _filtered[index];
                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: notification.read
                                        ? CovenantColors.surface
                                        : CovenantColors.blush,
                                    child: Icon(_icon(notification.type),
                                        color: CovenantColors.burgundy),
                                  ),
                                  title: Text(
                                    notification.title,
                                    style: TextStyle(
                                        fontWeight: notification.read
                                            ? FontWeight.normal
                                            : FontWeight.bold),
                                  ),
                                  subtitle: Text(notification.message),
                                  trailing: notification.read
                                      ? null
                                      : const Icon(Icons.circle,
                                          size: 9, color: CovenantColors.gold),
                                  onTap: () => _markRead(notification.id),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: CovenantColors.blush,
      );
}

class _NotificationSettings extends StatefulWidget {
  const _NotificationSettings({
    required this.matches,
    required this.messages,
    required this.likes,
    required this.system,
    required this.onChanged,
  });

  final bool matches;
  final bool messages;
  final bool likes;
  final bool system;
  final void Function(bool, bool, bool, bool) onChanged;

  @override
  State<_NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<_NotificationSettings> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();
  late bool _matches;
  late bool _messages;
  late bool _likes;
  late bool _system;

  @override
  void initState() {
    super.initState();
    _matches = widget.matches;
    _messages = widget.messages;
    _likes = widget.likes;
    _system = widget.system;
    if (_apiBaseUrl.isNotEmpty) _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await ProfileApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).getSettings();
      if (!mounted) return;
      setState(() {
        _matches = settings['matchesNotifications'] != false;
        _messages = settings['messagesNotifications'] != false;
        _likes = settings['likesNotifications'] != false;
      });
      _publishParent();
    } on CovenantApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not load notification preferences.')),
        );
    }
  }

  void _publishParent() =>
      widget.onChanged(_matches, _messages, _likes, _system);

  Future<void> _publish() async {
    _publishParent();
    if (_apiBaseUrl.isEmpty) return;
    try {
      await ProfileApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).updateNotificationSettings(
        likesNotifications: _likes,
        matchesNotifications: _matches,
        messagesNotifications: _messages,
      );
    } on CovenantApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not save notification preferences.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Notification settings')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SwitchListTile(
              title: const Text('Match notifications'),
              subtitle: const Text('When a mutual match is made'),
              value: _matches,
              onChanged: (value) {
                setState(() => _matches = value);
                _publish();
              },
            ),
            SwitchListTile(
              title: const Text('Messages'),
              subtitle: const Text('New conversation messages'),
              value: _messages,
              onChanged: (value) {
                setState(() => _messages = value);
                _publish();
              },
            ),
            SwitchListTile(
              title: const Text('Likes'),
              subtitle: const Text('Someone likes your profile'),
              value: _likes,
              onChanged: (value) {
                setState(() => _likes = value);
                _publish();
              },
            ),
            SwitchListTile(
              title: const Text('App updates'),
              subtitle: const Text('Important service and account notices'),
              value: _system,
              onChanged: (value) {
                setState(() => _system = value);
                _publish();
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Notification categories sync with your account when connected. Push delivery, system notices and quiet hours are not configured yet.',
              style: TextStyle(color: CovenantColors.muted),
            ),
          ],
        ),
      );
}
