import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/auth_api_client.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/profile_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.onSignedOut});
  final VoidCallback? onSignedOut;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _visible = true;
  bool _showOnline = false;
  bool _allowReadReceipts = true;
  bool _darkMode = false;
  bool _discoverable = true;
  bool _likesNotifications = true;
  bool _matchesNotifications = true;
  bool _messagesNotifications = true;
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();

  @override
  void initState() {
    super.initState();
    if (_apiBaseUrl.isNotEmpty) _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await ProfileApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).getSettings();
      if (!mounted) return;
      final visibility = settings['visibility']?.toString() ?? 'VISIBLE';
      setState(() {
        _visible = visibility != 'HIDDEN';
        _discoverable = visibility == 'VISIBLE';
        _showOnline = settings['showOnlineStatus'] == true;
        _allowReadReceipts = settings['readReceipts'] != false;
        _likesNotifications = settings['likesNotifications'] != false;
        _matchesNotifications = settings['matchesNotifications'] != false;
        _messagesNotifications = settings['messagesNotifications'] != false;
      });
    } on CovenantApiException catch (error) {
      if (mounted) _message(error.message);
    } catch (_) {
      if (mounted) _message('Could not load your account settings.');
    }
  }

  Future<void> _saveSettings() async {
    if (_apiBaseUrl.isEmpty) return;
    final visibility =
        !_visible ? 'HIDDEN' : (_discoverable ? 'VISIBLE' : 'PAUSED');
    try {
      await ProfileApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).updateSettings(
        visibility: visibility,
        showOnlineStatus: _showOnline,
        readReceipts: _allowReadReceipts,
        likesNotifications: _likesNotifications,
        matchesNotifications: _matchesNotifications,
        messagesNotifications: _messagesNotifications,
      );
    } on CovenantApiException catch (error) {
      if (mounted) _message(error.message);
    } catch (_) {
      if (mounted) _message('Could not save your settings. Please try again.');
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _confirm(String title, String message,
      {required String action,
      required VoidCallback onConfirm,
      bool destructive = false}) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: Colors.red.shade700)
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (accepted == true && mounted) onConfirm();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _section('Privacy and discovery', [
              SwitchListTile(
                value: _visible,
                onChanged: (value) {
                  setState(() => _visible = value);
                  _saveSettings();
                },
                title: const Text('Show my profile'),
                subtitle: const Text(
                    'Allow eligible members to discover your profile'),
                activeColor: CovenantColors.burgundy,
              ),
              SwitchListTile(
                value: _discoverable,
                onChanged: (value) {
                  setState(() => _discoverable = value);
                  _saveSettings();
                },
                title: const Text('Appear in discovery'),
                subtitle:
                    const Text('Pause discovery without deleting your account'),
                activeColor: CovenantColors.burgundy,
              ),
              SwitchListTile(
                value: _showOnline,
                onChanged: (value) {
                  setState(() => _showOnline = value);
                  _saveSettings();
                },
                title: const Text('Show online status'),
                subtitle: const Text('Let matches see when you are active'),
                activeColor: CovenantColors.burgundy,
              ),
              SwitchListTile(
                value: _allowReadReceipts,
                onChanged: (value) {
                  setState(() => _allowReadReceipts = value);
                  _saveSettings();
                },
                title: const Text('Read receipts'),
                subtitle: const Text('Share when you have read a message'),
                activeColor: CovenantColors.burgundy,
              ),
            ]),
            _section('Notifications', [
              ListTile(
                leading: const Icon(Icons.notifications_outlined,
                    color: CovenantColors.burgundy),
                title: const Text('Notification preferences'),
                subtitle: const Text('Manage likes, matches and messages'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _message(
                    'Notification preferences are available from the Notifications screen.'),
              ),
            ]),
            _section('Account security', [
              ListTile(
                leading: const Icon(Icons.lock_outline,
                    color: CovenantColors.burgundy),
                title: const Text('Change password'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _changePassword,
              ),
              ListTile(
                leading: const Icon(Icons.block_outlined,
                    color: CovenantColors.burgundy),
                title: const Text('Blocked members'),
                subtitle: const Text('Review and unblock members'),
                trailing: const Icon(Icons.chevron_right),
                onTap: _showBlockedMembers,
              ),
            ]),
            _section('App preferences', [
              SwitchListTile(
                value: _darkMode,
                onChanged: (value) {
                  setState(() => _darkMode = value);
                  _message(
                      'Theme preference is a prototype and is not applied yet.');
                },
                title: const Text('Dark appearance'),
                subtitle: const Text('Use a darker colour scheme'),
                activeColor: CovenantColors.burgundy,
              ),
              const ListTile(
                leading: Icon(Icons.language_outlined,
                    color: CovenantColors.burgundy),
                title: Text('Language'),
                subtitle: Text('English'),
              ),
            ]),
            _section('Your account', [
              ListTile(
                leading:
                    const Icon(Icons.logout, color: CovenantColors.burgundy),
                title: const Text('Sign out'),
                onTap: () => _confirm(
                  'Sign out?',
                  'You will need to sign in again to access Covenant.',
                  action: 'Sign out',
                  onConfirm: _performSignOut,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text('Delete account',
                    style: TextStyle(color: Colors.red)),
                subtitle:
                    const Text('Permanently remove your Covenant account'),
                onTap: () => _confirm(
                  'Delete your account?',
                  'Your account will be disabled immediately. Your data will be deleted or retained only as required by the applicable retention and legal policies.',
                  action: 'I understand',
                  destructive: true,
                  onConfirm: _performAccountDeletion,
                ),
              ),
            ]),
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                  'Privacy and appearance preferences are not yet synchronised with the server. Sign-out revokes the refresh session and clears credentials from secure storage.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: CovenantColors.muted, fontSize: 12, height: 1.4)),
            ),
          ],
        ),
      );

  Future<void> _performAccountDeletion() async {
    final client = AuthApiClient(
      baseUrl: _apiBaseUrl,
      sessionStore: _session,
    );
    try {
      await client.requestAccountDeletion();
      if (!mounted) return;
      if (widget.onSignedOut != null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        widget.onSignedOut!();
      } else {
        _message('Your account deletion request has been submitted.');
      }
    } on CovenantApiException catch (error) {
      if (mounted) _message(error.message);
    } catch (_) {
      if (mounted)
        _message('Could not submit your deletion request. Please try again.');
    } finally {
      client.close();
    }
  }

  Future<void> _performSignOut() async {
    const apiBaseUrl = String.fromEnvironment(
      'COVENANT_API_BASE_URL',
      defaultValue: 'https://covenant-api-qsx0.onrender.com',
    );
    final client = AuthApiClient(
      baseUrl: apiBaseUrl,
      sessionStore: CovenantSessionStore(),
    );
    try {
      await client.logout();
      if (!mounted) return;
      if (widget.onSignedOut != null) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        widget.onSignedOut!();
      } else {
        _message(
            'You have been signed out. Your secure session has been cleared.');
      }
    } catch (_) {
      if (mounted)
        _message('Your session could not be cleared. Please try again.');
    } finally {
      client.close();
    }
  }

  Widget _section(String title, List<Widget> children) => Card(
        color: CovenantColors.surface,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: CovenantColors.border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(title,
                style: const TextStyle(
                    color: CovenantColors.burgundy,
                    fontWeight: FontWeight.bold)),
          ),
          ...children,
        ]),
      );

  Future<void> _changePassword() async {
    final formKey = GlobalKey<FormState>();
    final current = TextEditingController();
    final next = TextEditingController();
    final confirm = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change password'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
                controller: current,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current password'),
                validator: (v) => (v == null || v.isEmpty)
                    ? 'Enter your current password'
                    : null),
            TextFormField(
                controller: next,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
                validator: (v) => (v == null || v.length < 8)
                    ? 'Use at least 8 characters'
                    : null),
            TextFormField(
                controller: confirm,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Confirm new password'),
                validator: (v) =>
                    v != next.text ? 'Passwords do not match' : null),
          ])),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate())
                  Navigator.pop(dialogContext, true);
              },
              child: const Text('Continue')),
        ],
      ),
    );
    current.dispose();
    next.dispose();
    confirm.dispose();
    if (saved == true && mounted)
      _message(
          'Password changes require the authentication service and are not connected yet.');
  }

  void _showBlockedMembers() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _BlockedMembersSheet(baseUrl: _apiBaseUrl, sessionStore: _session),
    );
  }
}

class _BlockedMembersSheet extends StatefulWidget {
  const _BlockedMembersSheet(
      {required this.baseUrl, required this.sessionStore});
  final String baseUrl;
  final CovenantSessionStore sessionStore;

  @override
  State<_BlockedMembersSheet> createState() => _BlockedMembersSheetState();
}

class _BlockedMembersSheetState extends State<_BlockedMembersSheet> {
  List<Map<String, dynamic>> _members = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.baseUrl.isNotEmpty) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ProfileApiClient(
        baseUrl: widget.baseUrl,
        sessionStore: widget.sessionStore,
      ).getBlockedMembers();
      if (mounted) setState(() => _members = rows);
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not load blocked members.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _unblock(String userId) async {
    try {
      await ProfileApiClient(
        baseUrl: widget.baseUrl,
        sessionStore: widget.sessionStore,
      ).unblockMember(userId);
      if (mounted) {
        setState(() =>
            _members.removeWhere((member) => member['blockedId'] == userId));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Member unblocked.')));
      }
    } on CovenantApiException catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not unblock this member.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_error!, textAlign: TextAlign.center),
                      TextButton(onPressed: _load, child: const Text('Retry')),
                    ])
                  : _members.isEmpty
                      ? const Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.block,
                              size: 38, color: CovenantColors.gold),
                          SizedBox(height: 12),
                          Text('No blocked members',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18)),
                          SizedBox(height: 8),
                          Text('Members you block will appear here.',
                              textAlign: TextAlign.center),
                        ])
                      : ListView(
                          shrinkWrap: true,
                          children: _members.map((member) {
                            final id = member['blockedId']?.toString() ?? '';
                            final blocked =
                                member['blocked'] as Map<String, dynamic>? ??
                                    {};
                            final profile =
                                blocked['profile'] as Map<String, dynamic>? ??
                                    {};
                            final name = profile['fullName']?.toString() ??
                                'Covenant member';
                            final city = profile['city']?.toString() ?? '';
                            return ListTile(
                              title: Text(name),
                              subtitle:
                                  Text(city.isEmpty ? 'Member ID: $id' : city),
                              trailing: TextButton(
                                  onPressed: () => _unblock(id),
                                  child: const Text('Unblock')),
                            );
                          }).toList(),
                        ),
        ),
      );
}
