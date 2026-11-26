import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../discovery/presentation/discovery_screen.dart';

@immutable
class CovenantMatch {
  const CovenantMatch({required this.id, required this.profile, required this.matchedAt});
  final String id;
  final CovenantMemberProfile profile;
  final DateTime matchedAt;
}

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key, this.matches = const []});
  final List<CovenantMatch> matches;

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return ListView(padding: const EdgeInsets.all(22), children: const [
        SizedBox(height: 22),
        Icon(Icons.favorite_border, size: 58, color: CovenantColors.gold),
        SizedBox(height: 16),
        Text('Your matches', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: CovenantColors.burgundyDark)),
        SizedBox(height: 10),
        Text('When you and another member like each other, your mutual match will appear here. Take your time and build connections with intention.',
          textAlign: TextAlign.center, style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
        SizedBox(height: 22),
        _MatchSafetyNote(),
      ]);
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Your mutual connections', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 8),
      const Text('A match is created only when both members have liked each other.', style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial')),
      const SizedBox(height: 14),
      ...matches.map((match) => Card(
        color: CovenantColors.surface, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: CovenantColors.border)),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: CircleAvatar(radius: 28, backgroundColor: CovenantColors.blush,
            backgroundImage: match.profile.photoUrl == null ? null : NetworkImage(match.profile.photoUrl!),
            child: match.profile.photoUrl == null ? const Icon(Icons.person, color: CovenantColors.burgundy) : null),
          title: Text('${match.profile.firstName}, ${match.profile.age}', style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${match.profile.city} • ${match.profile.denomination}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchCelebrationScreen(match: match))),
        ),
      )),
    ]);
  }
}

class MatchCelebrationScreen extends StatelessWidget {
  const MatchCelebrationScreen({super.key, required this.match});
  final CovenantMatch match;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('A mutual connection')),
    body: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.favorite, color: CovenantColors.gold, size: 68),
      const SizedBox(height: 20),
      Text('You and ${match.profile.firstName} like each other', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      Text('A thoughtful conversation is a good next step. Be kind, respectful and take the time to get to know one another.',
        textAlign: TextAlign.center, style: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
      const SizedBox(height: 24),
      const Text('Messaging will become available when the secure conversation service is connected.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: CovenantColors.muted, fontFamily: 'Arial')),
    ])),
  );
}

class _MatchSafetyNote extends StatelessWidget {
  const _MatchSafetyNote();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: CovenantColors.blush, borderRadius: BorderRadius.circular(16)),
    child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(Icons.shield_outlined, color: CovenantColors.burgundy),
      SizedBox(width: 12),
      Expanded(child: Text('Your safety matters. Never share financial details or send money to someone you have just met.', style: TextStyle(color: CovenantColors.ink, fontFamily: 'Arial', height: 1.4))),
    ]),
  );
}
