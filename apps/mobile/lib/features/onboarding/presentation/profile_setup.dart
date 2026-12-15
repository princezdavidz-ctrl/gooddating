import 'package:flutter/material.dart';
import '../../../app/app_theme.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/profile_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';
import 'partner_preferences.dart';

class ProfileSetupFlow extends StatefulWidget {
  const ProfileSetupFlow({super.key});
  @override
  State<ProfileSetupFlow> createState() => _ProfileSetupFlowState();
}

class _ProfileSetupFlowState extends State<ProfileSetupFlow> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _bio = TextEditingController();
  String? _gender;
  String _denomination = 'Non-denominational';
  String _attendance = 'Weekly';
  final Set<String> _values = {'Prayer', 'Honesty'};
  int _step = 0;
  bool _saving = false;
  String? _saveError;
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();

  static const denominations = [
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
  static const values = [
    'Prayer',
    'Bible study',
    'Worship',
    'Service',
    'Honesty',
    'Forgiveness',
    'Family',
    'Church community',
  ];

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_step == 0 && !_formKey.currentState!.validate()) return;
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    await _saveProfile();
  }

  Future<void> _saveProfile() async {
    if (_gender == null) {
      _notice('Please select your gender.');
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final api =
          ProfileApiClient(baseUrl: _apiBaseUrl, sessionStore: _session);
      final gender = switch (_gender) {
        'Woman' => 'WOMAN',
        'Man' => 'MAN',
        _ => 'PREFER_NOT_TO_SAY',
      };
      await api.savePersonal(
        fullName: _name.text,
        gender: gender,
        city: _city.text,
        bio: _bio.text,
      );
      await api.saveFaith(
        denomination: _denomination,
        churchAttendance: _attendance,
        faithValues: _values.toList(),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PartnerPreferencesFlow()),
      );
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _saveError = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _saveError =
            'Could not save your profile. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const titles = [
      'Tell us about yourself',
      'Your Christian faith',
      'A photo helps you shine'
    ];
    const descriptions = [
      'Share a few details to introduce yourself to the community.',
      'Every Christian tradition is welcome. Tell us what matters to you.',
      'Choose a clear, recent photo where people can see you.',
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step > 0) {
              setState(() => _step--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            child: Row(
                children: List.generate(
                    3,
                    (i) => Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: i <= _step
                                  ? CovenantColors.burgundy
                                  : CovenantColors.border,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ))),
          ),
          if (_saveError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(_saveError!,
                  style: const TextStyle(color: CovenantColors.burgundy)),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(titles[_step],
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(descriptions[_step],
                        style: const TextStyle(
                            color: CovenantColors.muted,
                            fontFamily: 'Arial',
                            height: 1.5)),
                    const SizedBox(height: 28),
                    if (_step == 0) _personalPage(),
                    if (_step == 1) _faithPage(),
                    if (_step == 2) _photoPage(),
                  ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: ElevatedButton(
              onPressed: _saving ? null : _continue,
              child: Text(_saving
                  ? 'Saving profile…'
                  : (_step == 2 ? 'Save profile and continue' : 'Continue')),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _personalPage() => Form(
        key: _formKey,
        child: Column(children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
                labelText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
            validator: (v) =>
                v == null || v.trim().length < 2 ? 'Enter your name.' : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _gender,
            decoration: const InputDecoration(
                labelText: 'Gender', prefixIcon: Icon(Icons.wc_outlined)),
            items: const [
              DropdownMenuItem(value: 'Woman', child: Text('Woman')),
              DropdownMenuItem(value: 'Man', child: Text('Man')),
              DropdownMenuItem(
                  value: 'Prefer not to say', child: Text('Prefer not to say')),
            ],
            onChanged: (v) => setState(() => _gender = v),
            validator: (v) => v == null ? 'Select an option.' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _city,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
                labelText: 'City or town',
                prefixIcon: Icon(Icons.location_on_outlined)),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter your location.' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _bio,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
                labelText: 'A little about you',
                alignLabelWithHint: true,
                hintText:
                    'Share your interests, values and what brings you joy...'),
            validator: (v) => v == null || v.trim().length < 10
                ? 'Please write at least 10 characters.'
                : null,
          ),
        ]),
      );

  Widget _faithPage() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Christian denomination',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _denomination,
          isExpanded: true,
          decoration:
              const InputDecoration(prefixIcon: Icon(Icons.church_outlined)),
          items: denominations
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: (v) => setState(() => _denomination = v ?? _denomination),
        ),
        const SizedBox(height: 22),
        const Text('How often do you attend church?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _attendance,
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.event_available_outlined)),
          items: const [
            'Weekly',
            'Several times a week',
            'Monthly',
            'Occasionally',
            'Currently exploring'
          ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) => setState(() => _attendance = v ?? _attendance),
        ),
        const SizedBox(height: 22),
        const Text('Faith values that matter to you',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Select all that apply.',
            style: TextStyle(
                color: CovenantColors.muted,
                fontFamily: 'Arial',
                fontSize: 12)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: values
              .map((v) => FilterChip(
                    label: Text(v),
                    selected: _values.contains(v),
                    selectedColor: CovenantColors.blush,
                    checkmarkColor: CovenantColors.burgundy,
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _values.add(v);
                      } else {
                        _values.remove(v);
                      }
                    }),
                  ))
              .toList(),
        ),
      ]);

  Widget _photoPage() => Column(children: [
        Container(
          width: 190,
          height: 210,
          decoration: BoxDecoration(
            color: CovenantColors.blush,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: CovenantColors.border),
          ),
          child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined,
                    size: 54, color: CovenantColors.burgundy),
                SizedBox(height: 10),
                Text('Add profile photo',
                    style: TextStyle(
                        color: CovenantColors.burgundy,
                        fontWeight: FontWeight.bold)),
              ]),
        ),
        const SizedBox(height: 18),
        const Text(
            'Photo upload will be connected when secure media storage is implemented. You can continue setup for now.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
        const SizedBox(height: 14),
        const Text(
            'Use a recent photo of yourself. Avoid images containing contact details or other people without their consent.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: CovenantColors.muted,
                fontFamily: 'Arial',
                fontSize: 12,
                height: 1.5)),
      ]);
}
