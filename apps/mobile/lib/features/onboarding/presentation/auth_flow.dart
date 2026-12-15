import 'package:flutter/material.dart';
import '../../../core/network/auth_api_client.dart';
import '../../../core/network/messaging_api_client.dart';
import '../../../core/network/profile_api_client.dart';
import '../../../core/storage/covenant_session_store.dart';
import '../../dashboard/presentation/covenant_dashboard.dart';
import '../../../app/app_theme.dart';
import 'profile_setup.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/logo.png',
          key: const ValueKey('covenant-logo'),
          width: compact ? 58 : 78,
          height: compact ? 58 : 78,
          fit: BoxFit.contain,
          semanticLabel: 'Covenant logo',
        ),
        const SizedBox(height: 10),
        Text(
          'Covenant',
          style: TextStyle(
            color: CovenantColors.burgundyDark,
            fontSize: compact ? 28 : 38,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text('Faith  •  Love  •  Forever',
            style: TextStyle(
                color: CovenantColors.muted,
                fontFamily: 'Arial',
                letterSpacing: .4)),
      ],
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFF7EA), Color(0xFFF2DFC6)],
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: -45,
            child: Icon(Icons.wb_sunny_outlined,
                size: 210, color: CovenantColors.gold.withOpacity(.12)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  const BrandMark(),
                  const SizedBox(height: 36),
                  const Icon(Icons.church_outlined,
                      size: 112, color: CovenantColors.burgundy),
                  const SizedBox(height: 26),
                  Text('Faith first. Genuine connection.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text('Marriage in mind.',
                      style: TextStyle(
                          color: CovenantColors.muted,
                          fontFamily: 'Arial',
                          fontSize: 16)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const WelcomeScreen())),
                    child: const Text('Begin your journey'),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                      'A place for intentional, Christ-centred relationships',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: CovenantColors.muted,
                          fontFamily: 'Arial',
                          fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _FlowScaffold(
      child: Column(
        children: [
          const Spacer(),
          const BrandMark(),
          const SizedBox(height: 34),
          Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              color: CovenantColors.blush,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.diversity_1,
                size: 104, color: CovenantColors.burgundy),
          ),
          const SizedBox(height: 28),
          Text('Welcome to Covenant',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const Text(
              'Meet people who share your faith and are ready to build a meaningful relationship.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: CovenantColors.muted,
                  fontFamily: 'Arial',
                  height: 1.5)),
          const Spacer(),
          ElevatedButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const OnboardingScreen())),
            child: const Text('Get started'),
          ),
          TextButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SignInScreen())),
            child: const Text('I already have an account'),
          ),
        ],
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int index = 0;
  static const pages = [
    (
      Icons.menu_book_rounded,
      'Faith at the centre',
      'Connect with fellow Christians who share your values and beliefs.'
    ),
    (
      Icons.favorite_border_rounded,
      'Grow together',
      'Build a relationship grounded in respect, prayer and shared purpose.'
    ),
    (
      Icons.handshake_outlined,
      'Intentional relationships',
      'Take your time, get to know one another and keep marriage in mind.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final page = pages[index];
    return _FlowScaffold(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _finish, child: const Text('Skip')),
          ),
          const Spacer(),
          Container(
            height: 230,
            width: double.infinity,
            decoration: BoxDecoration(
                color: CovenantColors.blush,
                borderRadius: BorderRadius.circular(28)),
            child: Icon(page.$1, size: 112, color: CovenantColors.burgundy),
          ),
          const SizedBox(height: 34),
          Text(page.$2,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Text(page.$3,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: CovenantColors.muted,
                  fontFamily: 'Arial',
                  height: 1.5)),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                3,
                (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == index ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == index
                            ? CovenantColors.burgundy
                            : CovenantColors.gold.withOpacity(.45),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    )),
          ),
          const Spacer(),
          ElevatedButton(
            onPressed: index == 2 ? _finish : () => setState(() => index++),
            child: Text(index == 2 ? 'Create account' : 'Next'),
          ),
        ],
      ),
    );
  }

  void _finish() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _showPassword = false;
  String? _error;

  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).login(email: _email.text, password: _password.text);
      if (!mounted) return;
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpScreen(
              challengeId: result['challengeId'].toString(),
              destination:
                  result['destination']?.toString() ?? _email.text.trim(),
            ),
          ));
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() =>
            _error = 'Unable to sign in. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Welcome back',
        subtitle: 'Sign in to continue your journey.',
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline)),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: CovenantColors.burgundy)),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _signIn,
            child: Text(_loading ? 'Signing in…' : 'Sign in'),
          ),
          Center(
              child: TextButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const PasswordResetRequestScreen())),
            child: const Text('Forgot password?'),
          )),
          const SizedBox(height: 8),
          Center(
              child: TextButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RegisterScreen())),
            child: const Text('New to Covenant? Create an account'),
          )),
        ],
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  DateTime? _dateOfBirth;
  bool accepted = false;
  bool _loading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  String? _error;

  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select your date of birth',
    );
    if (selected != null) setState(() => _dateOfBirth = selected);
  }

  int? _age(DateTime dob) {
    final now = DateTime.now();
    var value = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day))
      value--;
    return value;
  }

  Future<void> _register() async {
    final email = _email.text.trim();
    if (!email.contains('@') || _password.text.length < 10) {
      setState(() => _error =
          'Enter a valid email and a password of at least 10 characters.');
      return;
    }
    if (_password.text != _confirmPassword.text) {
      setState(() => _error = 'Your passwords do not match.');
      return;
    }
    if (_dateOfBirth == null || _age(_dateOfBirth!)! < 18) {
      setState(() =>
          _error = 'Select a date of birth confirming you are at least 18.');
      return;
    }
    if (!accepted) {
      setState(() =>
          _error = 'Please accept the Terms of Service and Privacy Policy.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).register(
        email: email,
        password: _password.text,
        dateOfBirth: _dateOfBirth!,
      );
      if (!mounted) return;
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpScreen(
              challengeId: result['challengeId'].toString(),
              destination: result['destination']?.toString() ?? email,
              isNewAccount: true,
            ),
          ));
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error =
            'Unable to create your account. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Create account',
        subtitle: 'Start building a relationship with purpose.',
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline)),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickDateOfBirth,
            icon: const Icon(Icons.calendar_month),
            label: Text(_dateOfBirth == null
                ? 'Date of birth (18+ only)'
                : '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(
              labelText: 'Password (at least 10 characters)',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmPassword,
            obscureText: !_showConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Confirm password',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                tooltip: _showConfirmPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showConfirmPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
              ),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: CovenantColors.burgundy,
            value: accepted,
            onChanged: (value) => setState(() => accepted = value ?? false),
            title: const Text(
                'I agree to the Terms of Service and Privacy Policy',
                style: TextStyle(fontFamily: 'Arial', fontSize: 12)),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style: const TextStyle(color: CovenantColors.burgundy)),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loading ? null : _register,
            child: Text(_loading ? 'Creating account…' : 'Create account'),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SignInScreen()),
              ),
              child: const Text('Already have an account? Log in'),
            ),
          ),
        ],
      );
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.challengeId,
    required this.destination,
    this.isNewAccount = false,
  });

  final String challengeId;
  final String destination;
  final bool isNewAccount;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;
  String? _notice;
  late String _challengeId;
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _session = CovenantSessionStore();

  @override
  void initState() {
    super.initState();
    _challengeId = widget.challengeId;
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
      setState(() => _error = 'Enter the six-digit verification code.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).verifyOtp(challengeId: _challengeId, code: _code.text);
      if (!mounted) return;
      var needsProfileSetup = widget.isNewAccount;
      if (!widget.isNewAccount) {
        final profile = await ProfileApiClient(
          baseUrl: _apiBaseUrl,
          sessionStore: _session,
        ).getMe();
        final completion = profile['completion'] as Map<String, dynamic>? ?? {};
        needsProfileSetup = completion['isComplete'] != true;
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => needsProfileSetup
              ? const ProfileSetupFlow()
              : const CovenantDashboard(),
        ),
        (route) => false,
      );
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error =
            'Verification failed. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).resendOtp(_challengeId);
      if (!mounted) return;
      setState(() {
        _challengeId = result['challengeId']?.toString() ?? _challengeId;
        _notice = 'A new verification code has been sent.';
      });
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(() => _error = 'Could not resend the code. Please try again.');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Verify your account',
        subtitle: 'Enter the 6-digit code sent to ${widget.destination}.',
        children: [
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            autofillHints: const [AutofillHints.oneTimeCode],
            decoration: const InputDecoration(
              labelText: '6-digit verification code',
              prefixIcon: Icon(Icons.verified_user_outlined),
              counterText: '',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: CovenantColors.burgundy)),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 8),
            Text(_notice!, style: const TextStyle(color: CovenantColors.gold)),
          ],
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: _loading ? null : _verify,
            child: Text(_loading ? 'Verifying…' : 'Verify account'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _resending || _loading ? null : _resend,
            child: Text(_resending
                ? 'Sending a new code…'
                : 'Resend verification code'),
          ),
          const SizedBox(height: 8),
          const Text(
            'A short cooldown applies between resend requests. Check your email inbox and spam folder.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: CovenantColors.muted, fontFamily: 'Arial', fontSize: 12),
          ),
        ],
      );
}

class PasswordResetRequestScreen extends StatefulWidget {
  const PasswordResetRequestScreen({super.key});

  @override
  State<PasswordResetRequestScreen> createState() =>
      _PasswordResetRequestScreenState();
}

class _PasswordResetRequestScreenState
    extends State<PasswordResetRequestScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _email = TextEditingController();
  final _session = CovenantSessionStore();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    if (!_email.text.trim().contains('@')) {
      setState(() =>
          _error = 'Enter the email address associated with your account.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).requestPasswordReset(_email.text);
      if (!mounted) return;
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PasswordResetConfirmScreen(
              challengeId: result['challengeId'].toString(),
              email: _email.text.trim(),
            ),
          ));
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(
            () => _error = 'Could not request a reset code. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Reset your password',
        subtitle:
            'Enter your account email. If an active account exists, we will send a reset code.',
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline)),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: CovenantColors.burgundy)),
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _loading ? null : _request,
            child: Text(_loading ? 'Requesting code…' : 'Send reset code'),
          ),
        ],
      );
}

class PasswordResetConfirmScreen extends StatefulWidget {
  const PasswordResetConfirmScreen(
      {super.key, required this.challengeId, required this.email});
  final String challengeId;
  final String email;

  @override
  State<PasswordResetConfirmScreen> createState() =>
      _PasswordResetConfirmScreenState();
}

class _PasswordResetConfirmScreenState
    extends State<PasswordResetConfirmScreen> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _session = CovenantSessionStore();
  late String _challengeId;
  bool _loading = false;
  bool _resending = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _challengeId = widget.challengeId;
  }

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
      setState(() => _error = 'Enter the six-digit reset code.');
      return;
    }
    if (_password.text.length < 10 || _password.text != _confirm.text) {
      setState(() =>
          _error = 'Enter matching passwords with at least 10 characters.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).confirmPasswordReset(
        challengeId: _challengeId,
        code: _code.text,
        newPassword: _password.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (route) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Password reset. Sign in with your new password.')),
      );
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted)
        setState(
            () => _error = 'Could not reset your password. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _resending = true;
      _error = null;
      _notice = null;
    });
    try {
      final result = await AuthApiClient(
        baseUrl: _apiBaseUrl,
        sessionStore: _session,
      ).resendOtp(_challengeId);
      if (mounted) {
        setState(() {
          _challengeId = result['challengeId']?.toString() ?? _challengeId;
          _notice = 'If the account exists, a new reset code has been sent.';
        });
      }
    } on CovenantApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not resend the reset code.');
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
        title: 'Choose a new password',
        subtitle: 'Enter the reset code sent to ' +
            widget.email +
            ' and choose a new password.',
        children: [
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
                labelText: '6-digit reset code', counterText: ''),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: !_showPassword,
            decoration: InputDecoration(
              labelText: 'New password (at least 10 characters)',
              suffixIcon: IconButton(
                tooltip: _showPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirm,
            obscureText: !_showConfirmPassword,
            decoration: InputDecoration(
              labelText: 'Confirm new password',
              suffixIcon: IconButton(
                tooltip: _showConfirmPassword ? 'Hide password' : 'Show password',
                icon: Icon(_showConfirmPassword ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _showConfirmPassword = !_showConfirmPassword),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: CovenantColors.burgundy)),
          ],
          if (_notice != null) ...[
            const SizedBox(height: 8),
            Text(_notice!, style: const TextStyle(color: CovenantColors.gold)),
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _loading ? null : _submit,
            child: Text(_loading ? 'Updating password…' : 'Update password'),
          ),
          TextButton(
            onPressed: _resending || _loading ? null : _resend,
            child: Text(_resending ? 'Sending…' : 'Resend reset code'),
          ),
        ],
      );
}

class _FlowScaffold extends StatelessWidget {
  const _FlowScaffold({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24), child: child),
        ),
      );
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold(
      {required this.title, required this.subtitle, required this.children});
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(leading: const BackButton()),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BrandMark(compact: true),
                const SizedBox(height: 30),
                Text(title,
                    style: Theme.of(context).textTheme.headlineMedium,
                    textAlign: TextAlign.center),
                const SizedBox(height: 8),
                Text(subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: CovenantColors.muted, fontFamily: 'Arial')),
                const SizedBox(height: 28),
                ...children,
              ],
            ),
          ),
        ),
      );
}
