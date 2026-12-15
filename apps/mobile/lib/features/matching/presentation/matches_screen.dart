import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/discovery_api_client.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';
import '../../messaging/presentation/conversations_screen.dart';
import '../../discovery/presentation/discovery_screen.dart';

@immutable
class CovenantMatch {
  const CovenantMatch(
      {required this.id, required this.profile, required this.matchedAt});
  final String id;
  final CovenantMemberProfile profile;
  final DateTime matchedAt;
}

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key, this.matches = const []});
  final List<CovenantMatch> matches;

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();
  List<CovenantMatch> _remoteMatches = [];
  bool _loading = false;
  String? _error;

  bool get _remoteMode => widget.matches.isEmpty && _apiBaseUrl.isNotEmpty;
  List<CovenantMatch> get _matches =>
      widget.matches.isNotEmpty ? widget.matches : _remoteMatches;

  @override
  void initState() {
    super.initState();
    if (_remoteMode) _loadMatches();
  }

  CovenantMemberProfile _memberFromJson(Map<String, dynamic> member) {
    final profile = member['profile'] as Map<String, dynamic>? ?? {};
    final faith = member['faithProfile'] as Map<String, dynamic>? ?? {};
    final fullName =
        profile['fullName']?.toString().trim() ?? 'Covenant member';
    return CovenantMemberProfile(
      id: member['id']?.toString() ?? '',
      firstName: fullName.split(RegExp(r'\s+')).first,
      age: (member['age'] as num?)?.toInt() ?? 18,
      city: profile['city']?.toString() ?? '',
      denomination: faith['denomination']?.toString() ?? 'Christian',
      bio: profile['bio']?.toString() ?? '',
      faithValues: (faith['faithValues'] as List<dynamic>? ?? [])
          .map((v) => v.toString())
          .toList(),
      churchAttendance:
          faith['churchAttendance']?.toString() ?? 'Not specified',
      photoUrl: profile['photoUrl']?.toString(),
    );
  }

  Future<void> _loadMatches() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows =
          await DiscoveryApiClient(baseUrl: _apiBaseUrl, sessionStore: _session)
              .getMatches();
      if (!mounted) return;
      setState(() {
        _remoteMatches = rows
            .map((row) => CovenantMatch(
                  id: row['id']?.toString() ?? '',
                  matchedAt:
                      DateTime.tryParse(row['createdAt']?.toString() ?? '') ??
                          DateTime.now(),
                  profile: _memberFromJson(
                      row['member'] as Map<String, dynamic>? ?? {}),
                ))
            .toList();
      });
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error =
            'Could not load your matches. Check your connection and try again.');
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
          ElevatedButton(onPressed: _loadMatches, child: const Text('Retry')),
        ]),
      ));
    }
    final matches = _matches;
    if (matches.isEmpty) {
      return ListView(padding: const EdgeInsets.all(22), children: const [
        SizedBox(height: 22),
        Icon(Icons.favorite_border, size: 58, color: CovenantColors.gold),
        SizedBox(height: 16),
        Text('Your matches',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: CovenantColors.burgundyDark)),
        SizedBox(height: 10),
        Text(
            'When you and another member like each other, your mutual match will appear here. Take your time and build connections with intention.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
        SizedBox(height: 22),
        _MatchSafetyNote(),
      ]);
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Your mutual connections',
          style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text(
          'A match is created only when both members have liked each other.',
          style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial')),
      const SizedBox(height: 14),
      ...matches.map((match) => Card(
            color: CovenantColors.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: CovenantColors.border)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: CircleAvatar(
                  radius: 28,
                  backgroundColor: CovenantColors.blush,
                  backgroundImage: match.profile.photoUrl == null
                      ? null
                      : NetworkImage(match.profile.photoUrl!),
                  child: match.profile.photoUrl == null
                      ? const Icon(Icons.person, color: CovenantColors.burgundy)
                      : null),
              title: Text('${match.profile.firstName}, ${match.profile.age}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle:
                  Text('${match.profile.city} • ${match.profile.denomination}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MatchCelebrationScreen(match: match))),
            ),
          )),
    ]);
  }
}

class MatchCelebrationScreen extends StatefulWidget {
  const MatchCelebrationScreen({super.key, required this.match});
  final CovenantMatch match;

  @override
  State<MatchCelebrationScreen> createState() => _MatchCelebrationScreenState();
}

class _MatchCelebrationScreenState extends State<MatchCelebrationScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();
  bool _opening = false;
  String? _error;

  Future<void> _startConversation() async {
    setState(() {
      _opening = true;
      _error = null;
    });
    final api =
        MessagingApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
    try {
      final row = await api.openConversationFromMatch(widget.match.id);
      if (!mounted) return;
      final conversation = CovenantConversation(
        id: row['id']?.toString() ?? '',
        matchId: widget.match.id,
        remote: true,
        member: widget.match.profile,
        updatedAt: DateTime.tryParse(row['updatedAt']?.toString() ?? '') ??
            DateTime.now(),
      );
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => ChatScreen(conversation: conversation)));
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() =>
            _error = 'Could not open this conversation. Please try again.');
    } finally {
      api.close();
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('A mutual connection')),
        body: Padding(
            padding: const EdgeInsets.all(24),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.favorite, color: CovenantColors.gold, size: 68),
              const SizedBox(height: 20),
              Text('You and ${widget.match.profile.firstName} like each other',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
              const Text(
                  'A thoughtful conversation is a good next step. Be kind, respectful and take the time to get to know one another.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: CovenantColors.muted,
                      fontFamily: 'Arial',
                      height: 1.5)),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: CovenantColors.burgundy)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _opening ? null : _startConversation,
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: Text(_opening
                        ? 'Opening conversation…'
                        : 'Start conversation'),
                  )),
            ])),
      );
}

class _MatchSafetyNote extends StatelessWidget {
  const _MatchSafetyNote();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: CovenantColors.blush,
            borderRadius: BorderRadius.circular(16)),
        child:
            const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.shield_outlined, color: CovenantColors.burgundy),
          SizedBox(width: 12),
          Expanded(
              child: Text(
                  'Your safety matters. Never share financial details or send money to someone you have just met.',
                  style: TextStyle(
                      color: CovenantColors.ink,
                      fontFamily: 'Arial',
                      height: 1.4))),
        ]),
      );
}
