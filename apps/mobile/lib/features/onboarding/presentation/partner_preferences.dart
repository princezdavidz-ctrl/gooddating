import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/profile_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';
import '../../dashboard/presentation/covenant_dashboard.dart';

class PartnerPreferencesFlow extends StatefulWidget {
  const PartnerPreferencesFlow({super.key});

  @override
  State<PartnerPreferencesFlow> createState() => _PartnerPreferencesFlowState();
}

class _PartnerPreferencesFlowState extends State<PartnerPreferencesFlow> {
  RangeValues _ageRange = const RangeValues(24, 38);
  double _distance = 50;
  String _location = 'My current city';
  String _relationshipIntent = 'Marriage';
  String _marriageTimeline = 'Within 1–2 years';
  String _education = 'Any';
  String _churchLife = 'Important to me';
  final Set<String> _denominations = {'Any Christian denomination'};
  final Set<String> _faithValues = {'Prayer', 'Honesty', 'Family'};
  bool _openToLongDistance = false;
  bool _saving = false;
  String? _saveError;
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();

  static const _denominationOptions = [
    'Any Christian denomination',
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
    'Other',
  ];
  static const _faithOptions = [
    'Prayer',
    'Bible study',
    'Worship',
    'Service',
    'Honesty',
    'Forgiveness',
    'Family',
    'Church community',
  ];

  void _toggle(Set<String> selected, String value,
      {bool exclusiveAny = false}) {
    setState(() {
      if (exclusiveAny && value == 'Any Christian denomination') {
        selected
          ..clear()
          ..add(value);
      } else if (exclusiveAny &&
          selected.contains('Any Christian denomination')) {
        selected
          ..remove('Any Christian denomination')
          ..add(value);
      } else if (selected.contains(value)) {
        selected.remove(value);
      } else {
        selected.add(value);
      }
    });
  }

  Future<void> _savePreferences() async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final locationScope = switch (_location) {
        'My current city' => 'CITY',
        'Within my country' => 'COUNTRY',
        _ => 'GLOBAL',
      };
      final selectedDenominations =
          _denominations.contains('Any Christian denomination')
              ? <String>[]
              : _denominations.toList();
      final relationshipIntent =
          _relationshipIntent == 'Marriage' ? 'MARRIAGE' : 'LONG_TERM';
      final api =
          ProfileApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      await api.savePreferences(
        minimumAge: _ageRange.start.round(),
        maximumAge: _ageRange.end.round(),
        locationScope: locationScope,
        allowLongDistance: _openToLongDistance,
        maximumDistanceKm: _distance.round(),
        educationPreference: _education,
        denominations: selectedDenominations,
        faithValues: _faithValues.toList(),
        relationshipIntent: relationshipIntent,
        marriageTimeline: _marriageTimeline,
        churchImportance: _churchLife,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const CovenantDashboard()),
        (route) => false,
      );
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _saveError = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _saveError =
            'Could not save preferences. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Partner preferences')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                children: [
                  Text('What are you praying for?',
                      style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  const Text(
                      'Set your preferences. You can update them whenever your priorities change.',
                      style: TextStyle(
                          color: CovenantColors.muted,
                          fontFamily: 'Arial',
                          height: 1.5)),
                  const SizedBox(height: 24),
                  _sectionTitle('Age range'),
                  Text(
                      '${_ageRange.start.round()} – ${_ageRange.end.round()} years',
                      style: const TextStyle(
                          color: CovenantColors.burgundy,
                          fontWeight: FontWeight.bold)),
                  RangeSlider(
                    values: _ageRange,
                    min: 18,
                    max: 80,
                    divisions: 62,
                    activeColor: CovenantColors.burgundy,
                    labels: RangeLabels(_ageRange.start.round().toString(),
                        _ageRange.end.round().toString()),
                    onChanged: (v) => setState(() => _ageRange = v),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Preferred location'),
                  DropdownButtonFormField<String>(
                    value: _location,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_on_outlined)),
                    items: const [
                      DropdownMenuItem(
                          value: 'My current city',
                          child: Text('My current city')),
                      DropdownMenuItem(
                          value: 'Within my country',
                          child: Text('Within my country')),
                      DropdownMenuItem(
                          value: 'Anywhere', child: Text('Anywhere')),
                    ],
                    onChanged: (v) =>
                        setState(() => _location = v ?? _location),
                  ),
                  const SizedBox(height: 16),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _sectionTitle('Distance'),
                        Text('${_distance.round()} km',
                            style: const TextStyle(
                                color: CovenantColors.burgundy,
                                fontWeight: FontWeight.bold)),
                      ]),
                  Slider(
                    value: _distance,
                    min: 5,
                    max: 500,
                    divisions: 99,
                    activeColor: CovenantColors.burgundy,
                    onChanged: (v) => setState(() => _distance = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: CovenantColors.burgundy,
                    title: const Text('Open to long-distance relationships'),
                    value: _openToLongDistance,
                    onChanged: (v) => setState(() => _openToLongDistance = v),
                  ),
                  const Divider(height: 30, color: CovenantColors.border),
                  _sectionTitle('Christian denomination'),
                  const SizedBox(height: 6),
                  const Text(
                      'Choose one or more traditions. Select “Any” to include all denominations.',
                      style: TextStyle(
                          color: CovenantColors.muted,
                          fontFamily: 'Arial',
                          fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _denominationOptions
                          .map((v) => FilterChip(
                                label: Text(v),
                                selected: _denominations.contains(v),
                                selectedColor: CovenantColors.blush,
                                checkmarkColor: CovenantColors.burgundy,
                                onSelected: (_) => _toggle(_denominations, v,
                                    exclusiveAny: true),
                              ))
                          .toList()),
                  const Divider(height: 30, color: CovenantColors.border),
                  _sectionTitle('Faith compatibility'),
                  const SizedBox(height: 6),
                  const Text('Faith qualities you hope to share.',
                      style: TextStyle(
                          color: CovenantColors.muted,
                          fontFamily: 'Arial',
                          fontSize: 12)),
                  const SizedBox(height: 8),
                  Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _faithOptions
                          .map((v) => FilterChip(
                                label: Text(v),
                                selected: _faithValues.contains(v),
                                selectedColor: CovenantColors.blush,
                                checkmarkColor: CovenantColors.burgundy,
                                onSelected: (_) => _toggle(_faithValues, v),
                              ))
                          .toList()),
                  const Divider(height: 30, color: CovenantColors.border),
                  _sectionTitle('Relationship intention'),
                  const SizedBox(height: 8),
                  _choiceGroup(
                    value: _relationshipIntent,
                    options: const [
                      'Marriage',
                      'A serious relationship leading to marriage'
                    ],
                    onChanged: (v) => setState(() => _relationshipIntent = v),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('When would you hope to marry?'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _marriageTimeline,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.favorite_outline)),
                    items: const [
                      'As soon as we are ready',
                      'Within 1–2 years',
                      'Within 3–5 years',
                      'Not setting a timeline'
                    ]
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) => setState(
                        () => _marriageTimeline = v ?? _marriageTimeline),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Education preference'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _education,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.school_outlined)),
                    items: const [
                      'Any',
                      'Secondary',
                      'College or vocational',
                      'University',
                      'Postgraduate'
                    ]
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _education = v ?? _education),
                  ),
                  const SizedBox(height: 16),
                  _sectionTitle('Church and community life'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _churchLife,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.church_outlined)),
                    items: const [
                      'Very important to me',
                      'Important to me',
                      'Flexible',
                      'Still exploring'
                    ]
                        .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _churchLife = v ?? _churchLife),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: CovenantColors.blush,
                        borderRadius: BorderRadius.circular(16)),
                    child: const Text(
                        'Your preferences guide discovery. They do not guarantee compatibility, and you remain in control of who you like or connect with.',
                        style: TextStyle(
                            color: CovenantColors.muted,
                            fontFamily: 'Arial',
                            fontSize: 12,
                            height: 1.5)),
                  ),
                ],
              ),
            ),
            if (_saveError != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Text(_saveError!,
                    style: const TextStyle(color: CovenantColors.burgundy)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
              child: ElevatedButton(
                onPressed: _saving ? null : _savePreferences,
                child:
                    Text(_saving ? 'Saving preferences…' : 'Save preferences'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: const TextStyle(
          color: CovenantColors.ink,
          fontSize: 15,
          fontWeight: FontWeight.bold));

  Widget _choiceGroup(
      {required String value,
      required List<String> options,
      required ValueChanged<String> onChanged}) {
    return Column(
        children: options
            .map((option) => RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  activeColor: CovenantColors.burgundy,
                  value: option,
                  groupValue: value,
                  onChanged: (v) {
                    if (v != null) onChanged(v);
                  },
                  title: Text(option,
                      style:
                          const TextStyle(fontFamily: 'Arial', fontSize: 14)),
                ))
            .toList());
  }
}
