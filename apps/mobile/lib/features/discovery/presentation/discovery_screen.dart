import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/discovery_api_client.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';

@immutable
class CovenantMemberProfile {
  const CovenantMemberProfile({
    required this.id,
    required this.firstName,
    required this.age,
    required this.city,
    required this.denomination,
    required this.bio,
    required this.faithValues,
    this.churchAttendance = 'Weekly',
    this.education,
    this.photoUrl,
  });

  final String id;
  final String firstName;
  final int age;
  final String city;
  final String denomination;
  final String bio;
  final List<String> faithValues;
  final String churchAttendance;
  final String? education;
  final String? photoUrl;
}

class CovenantMatchRules {
  const CovenantMatchRules();

  bool isMutualMatch({
    required String currentUserId,
    required String otherUserId,
    required Set<String> currentUserLikes,
    required Set<String> otherUserLikes,
  }) {
    if (currentUserId == otherUserId) return false;
    return currentUserLikes.contains(otherUserId) &&
        otherUserLikes.contains(currentUserId);
  }

  double faithCompatibility({
    required Set<String> currentValues,
    required Set<String> otherValues,
  }) {
    if (currentValues.isEmpty || otherValues.isEmpty) return 0;
    final shared = currentValues.intersection(otherValues).length;
    final total = currentValues.union(otherValues).length;
    return total == 0 ? 0 : shared / total;
  }
}

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key, this.profiles = const []});
  final List<CovenantMemberProfile> profiles;

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  final Set<String> _liked = {};
  final Set<String> _passed = {};
  final _session = CovenantSessionStore();
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  List<CovenantMemberProfile> _remoteProfiles = [];
  bool _loading = false;
  String? _loadError;
  int _minimumAge = 18;
  int _maximumAge = 80;
  String _denomination = 'Any denomination';

  bool get _remoteMode => widget.profiles.isEmpty && _apiBaseUrl.isNotEmpty;
  List<CovenantMemberProfile> get _allProfiles =>
      widget.profiles.isNotEmpty ? widget.profiles : _remoteProfiles;

  @override
  void initState() {
    super.initState();
    if (_remoteMode) _loadProfiles();
  }

  CovenantMemberProfile _fromJson(Map<String, dynamic> item) {
    final profile = item['profile'] as Map<String, dynamic>? ?? {};
    final faith = item['faithProfile'] as Map<String, dynamic>? ?? {};
    final fullName =
        profile['fullName']?.toString().trim() ?? 'Covenant member';
    final firstName = fullName.split(RegExp(r'\s+')).first;
    return CovenantMemberProfile(
      id: item['id']?.toString() ?? '',
      firstName: firstName,
      age: (item['age'] as num?)?.toInt() ?? 18,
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

  Future<void> _loadProfiles() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final rows =
          await DiscoveryApiClient(baseUrl: _apiBaseUrl, sessionStore: _session)
              .getProfiles();
      if (!mounted) return;
      setState(() => _remoteProfiles = rows.map(_fromJson).toList());
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _loadError = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _loadError =
            'Could not load profiles. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _swipe(CovenantMemberProfile profile, String action) async {
    if (_remoteMode) {
      try {
        final result = await DiscoveryApiClient(
                baseUrl: _apiBaseUrl, sessionStore: _session)
            .swipe(targetUserId: profile.id, action: action);
        if (!mounted) return;
        setState(() {
          if (action == 'LIKE') _liked.add(profile.id);
          if (action == 'PASS') _passed.add(profile.id);
        });
        if (result['matched'] == true && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('It’s a mutual match! Open Matches to connect.')),
          );
        }
      } on CovenantApiException catch (error) {
        if (mounted)
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.message)));
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('Your action could not be saved. Please try again.')),
          );
      }
      return;
    }
    setState(() {
      if (action == 'LIKE') _liked.add(profile.id);
      if (action == 'PASS') _passed.add(profile.id);
    });
  }

  List<CovenantMemberProfile> get _visibleProfiles => _allProfiles
      .where((profile) =>
          !_liked.contains(profile.id) &&
          !_passed.contains(profile.id) &&
          profile.age >= _minimumAge &&
          profile.age <= _maximumAge &&
          (_denomination == 'Any denomination' ||
              profile.denomination == _denomination))
      .toList();

  @override
  Widget build(BuildContext context) {
    final profiles = _visibleProfiles;
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null)
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(_loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(
                    onPressed: _loadProfiles, child: const Text('Retry'))
              ])));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      children: [
        Text('Discover with intention',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
            'Meet Christian singles who are seeking a meaningful relationship.',
            style: TextStyle(
                color: CovenantColors.muted,
                fontFamily: 'Arial',
                height: 1.45)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: Text('${profiles.length} profiles',
                  style: const TextStyle(
                      color: CovenantColors.muted, fontFamily: 'Arial'))),
          OutlinedButton.icon(
            onPressed: _openFilters,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: const Text('Filters'),
          ),
        ]),
        const SizedBox(height: 12),
        if (profiles.isEmpty)
          const _DiscoveryEmptyState()
        else
          ...profiles.map((profile) => Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: _DiscoveryProfileCard(
                  profile: profile,
                  onOpen: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfileDetailScreen(
                          profile: profile,
                          onLike: () {
                            _swipe(profile, 'LIKE');
                            Navigator.pop(context);
                          },
                        ),
                      )),
                  onLike: () => _swipe(profile, 'LIKE'),
                  onPass: () => _swipe(profile, 'PASS'),
                ),
              )),
        const SizedBox(height: 8),
        const Text(
            'Profiles and interactions will be supplied by the verified-member discovery service.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: CovenantColors.muted,
                fontFamily: 'Arial',
                fontSize: 11)),
      ],
    );
  }

  Future<void> _openFilters() async {
    var minAge = _minimumAge.toDouble();
    var maxAge = _maximumAge.toDouble();
    var denomination = _denomination;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: CovenantColors.ivory,
      builder: (sheetContext) => StatefulBuilder(
          builder: (context, setSheetState) => Padding(
                padding: EdgeInsets.fromLTRB(
                    22, 24, 22, MediaQuery.of(context).viewInsets.bottom + 28),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Discovery filters',
                          style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 20),
                      Text('Age: ${minAge.round()}–${maxAge.round()}'),
                      RangeSlider(
                        values: RangeValues(minAge, maxAge),
                        min: 18,
                        max: 80,
                        divisions: 62,
                        activeColor: CovenantColors.burgundy,
                        onChanged: (v) => setSheetState(() {
                          minAge = v.start;
                          maxAge = v.end;
                        }),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: denomination,
                        decoration:
                            const InputDecoration(labelText: 'Denomination'),
                        items: const [
                          'Any denomination',
                          'Anglican',
                          'Baptist',
                          'Catholic',
                          'Evangelical',
                          'Lutheran',
                          'Methodist',
                          'Pentecostal',
                          'Presbyterian',
                          'Seventh-day Adventist',
                          'Orthodox',
                          'Non-denominational',
                          'Other'
                        ]
                            .map((v) =>
                                DropdownMenuItem(value: v, child: Text(v)))
                            .toList(),
                        onChanged: (v) => setSheetState(
                            () => denomination = v ?? denomination),
                      ),
                      const SizedBox(height: 22),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _minimumAge = minAge.round();
                            _maximumAge = maxAge.round();
                            _denomination = denomination;
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: const Text('Apply filters'),
                      ),
                    ]),
              )),
    );
  }
}

class _DiscoveryProfileCard extends StatelessWidget {
  const _DiscoveryProfileCard(
      {required this.profile,
      required this.onOpen,
      required this.onLike,
      required this.onPass});
  final CovenantMemberProfile profile;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) => Card(
        color: CovenantColors.surface,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: CovenantColors.border)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          GestureDetector(
            onTap: onOpen,
            child: Container(
              height: 190,
              color: CovenantColors.blush,
              child: profile.photoUrl == null
                  ? const Icon(Icons.person_rounded,
                      size: 100, color: CovenantColors.burgundy)
                  : Image.network(profile.photoUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.person,
                          size: 100, color: CovenantColors.burgundy)),
            ),
          ),
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${profile.firstName}, ${profile.age}',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text('${profile.city} • ${profile.denomination}',
                        style: const TextStyle(
                            color: CovenantColors.muted,
                            fontFamily: 'Arial',
                            fontSize: 12)),
                    const SizedBox(height: 10),
                    Text(profile.bio,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: CovenantColors.ink,
                            fontFamily: 'Arial',
                            height: 1.4)),
                    const SizedBox(height: 10),
                    Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: profile.faithValues
                            .take(4)
                            .map((v) => Chip(
                                  label: Text(v,
                                      style: const TextStyle(fontSize: 10)),
                                  backgroundColor: CovenantColors.blush,
                                  side: BorderSide.none,
                                  visualDensity: VisualDensity.compact,
                                ))
                            .toList()),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                          child: OutlinedButton.icon(
                              onPressed: onPass,
                              icon: const Icon(Icons.close),
                              label: const Text('Pass'))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: ElevatedButton.icon(
                              onPressed: onLike,
                              icon: const Icon(Icons.favorite_border),
                              label: const Text('Like'))),
                    ]),
                    Align(
                        alignment: Alignment.center,
                        child: TextButton(
                            onPressed: onOpen,
                            child: const Text('View full profile'))),
                  ])),
        ]),
      );
}

class ProfileDetailScreen extends StatelessWidget {
  const ProfileDetailScreen(
      {super.key, required this.profile, required this.onLike});
  final CovenantMemberProfile profile;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Container(
            height: 260,
            decoration: BoxDecoration(
                color: CovenantColors.blush,
                borderRadius: BorderRadius.circular(22)),
            child: profile.photoUrl == null
                ? const Icon(Icons.person,
                    size: 120, color: CovenantColors.burgundy)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Image.network(profile.photoUrl!, fit: BoxFit.cover)),
          ),
          const SizedBox(height: 18),
          Text('${profile.firstName}, ${profile.age}',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 5),
          Text('${profile.city} • ${profile.denomination}',
              style: const TextStyle(
                  color: CovenantColors.muted, fontFamily: 'Arial')),
          const SizedBox(height: 22),
          Text('About', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(profile.bio,
              style: const TextStyle(fontFamily: 'Arial', height: 1.5)),
          const SizedBox(height: 20),
          Text('Faith and community',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('Church attendance: ${profile.churchAttendance}',
              style: const TextStyle(fontFamily: 'Arial')),
          if (profile.education != null)
            Text('Education: ${profile.education}',
                style: const TextStyle(fontFamily: 'Arial')),
          const SizedBox(height: 12),
          Wrap(
              spacing: 8,
              children: profile.faithValues
                  .map((v) => Chip(
                      label: Text(v),
                      backgroundColor: CovenantColors.blush,
                      side: BorderSide.none))
                  .toList()),
          const SizedBox(height: 24),
          ElevatedButton.icon(
              onPressed: onLike,
              icon: const Icon(Icons.favorite),
              label: const Text('Like this profile')),
        ]),
      );
}

class _DiscoveryEmptyState extends StatelessWidget {
  const _DiscoveryEmptyState();
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
            color: CovenantColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CovenantColors.border)),
        child: const Column(children: [
          Icon(Icons.people_outline, size: 48, color: CovenantColors.gold),
          SizedBox(height: 14),
          Text('No profiles available yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: CovenantColors.burgundyDark)),
          SizedBox(height: 8),
          Text(
              'When verified members join and become eligible for discovery, their profiles will appear here. Your filters can be adjusted at any time.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: CovenantColors.muted,
                  fontFamily: 'Arial',
                  height: 1.5,
                  fontSize: 13)),
        ]),
      );
}
