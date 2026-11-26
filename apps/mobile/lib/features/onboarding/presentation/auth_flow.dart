import 'package:flutter/material.dart';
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
        Container(
          width: compact ? 58 : 78,
          height: compact ? 58 : 78,
          decoration: const BoxDecoration(
            color: CovenantColors.burgundy,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.favorite, color: CovenantColors.gold, size: compact ? 30 : 42),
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
            style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', letterSpacing: .4)),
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
            top: 0, right: -45,
            child: Icon(Icons.wb_sunny_outlined, size: 210, color: CovenantColors.gold.withOpacity(.12)),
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
                  const Icon(Icons.church_outlined, size: 112, color: CovenantColors.burgundy),
                  const SizedBox(height: 26),
                  Text('Faith first. Genuine connection.',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text('Marriage in mind.',
                      style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', fontSize: 16)),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WelcomeScreen())),
                    child: const Text('Begin your journey'),
                  ),
                  const SizedBox(height: 18),
                  const Text('A place for intentional, Christ-centred relationships',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', fontSize: 12)),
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
            child: const Icon(Icons.diversity_1, size: 104, color: CovenantColors.burgundy),
          ),
          const SizedBox(height: 28),
          Text('Welcome to Covenant', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const Text('Meet people who share your faith and are ready to build a meaningful relationship.',
              textAlign: TextAlign.center,
              style: TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
          const Spacer(),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OnboardingScreen())),
            child: const Text('Get started'),
          ),
          TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignInScreen())),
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
    (Icons.menu_book_rounded, 'Faith at the centre', 'Connect with fellow Christians who share your values and beliefs.'),
    (Icons.favorite_border_rounded, 'Grow together', 'Build a relationship grounded in respect, prayer and shared purpose.'),
    (Icons.handshake_outlined, 'Intentional relationships', 'Take your time, get to know one another and keep marriage in mind.'),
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
            decoration: BoxDecoration(color: CovenantColors.blush, borderRadius: BorderRadius.circular(28)),
            child: Icon(page.$1, size: 112, color: CovenantColors.burgundy),
          ),
          const SizedBox(height: 34),
          Text(page.$2, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Text(page.$3, textAlign: TextAlign.center,
              style: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial', height: 1.5)),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == index ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? CovenantColors.burgundy : CovenantColors.gold.withOpacity(.45),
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

  void _finish() => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
}

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Welcome back',
    subtitle: 'Sign in to continue your journey.',
    children: [
      const _Field(label: 'Email address', icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
      const SizedBox(height: 14),
      const _Field(label: 'Password', icon: Icons.lock_outline, obscure: true),
      Align(alignment: Alignment.centerRight, child: TextButton(onPressed: () {}, child: const Text('Forgot password?'))),
      ElevatedButton(onPressed: () {}, child: const Text('Sign in')),
      const SizedBox(height: 18),
      Center(child: TextButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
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
  bool accepted = false;

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Create account',
    subtitle: 'Start building a relationship with purpose.',
    children: [
      const _Field(label: 'Full name', icon: Icons.person_outline),
      const SizedBox(height: 12),
      const _Field(label: 'Email address', icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
      const SizedBox(height: 12),
      const _Field(label: 'Phone number', icon: Icons.phone_outlined, keyboardType: TextInputType.phone),
      const SizedBox(height: 12),
      const _Field(label: 'Password', icon: Icons.lock_outline, obscure: true),
      const SizedBox(height: 12),
      const _Field(label: 'Confirm password', icon: Icons.lock_outline, obscure: true),
      const SizedBox(height: 8),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        activeColor: CovenantColors.burgundy,
        value: accepted,
        onChanged: (value) => setState(() => accepted = value ?? false),
        title: const Text('I agree to the Terms of Service and Privacy Policy',
            style: TextStyle(fontFamily: 'Arial', fontSize: 12)),
        controlAffinity: ListTileControlAffinity.leading,
      ),
      const SizedBox(height: 12),
      ElevatedButton(
        onPressed: accepted
            ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OtpScreen()))
            : null,
        child: const Text('Create account'),
      ),
    ],
  );
}

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Verify your account',
    subtitle: 'Enter the 6-digit verification code sent to your email or phone.',
    children: [
      const SizedBox(height: 20),
      const _Field(label: '6-digit verification code', icon: Icons.verified_user_outlined,
          keyboardType: TextInputType.number),
      const SizedBox(height: 22),
      ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileSetupFlow())), child: const Text('Verify account')),
      Center(child: TextButton(onPressed: () {}, child: const Text('Resend code'))),
    ],
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.icon, this.obscure = false, this.keyboardType});
  final String label;
  final IconData icon;
  final bool obscure;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => TextField(
    obscureText: obscure,
    keyboardType: keyboardType,
    decoration: InputDecoration(
      prefixIcon: Icon(icon, color: CovenantColors.burgundy),
      hintText: label,
    ),
  );
}

class _FlowScaffold extends StatelessWidget {
  const _FlowScaffold({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(padding: const EdgeInsets.fromLTRB(24, 12, 24, 24), child: child),
    ),
  );
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({required this.title, required this.subtitle, required this.children});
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
            Text(title, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center,
                style: const TextStyle(color: CovenantColors.muted, fontFamily: 'Arial')),
            const SizedBox(height: 28),
            ...children,
          ],
        ),
      ),
    ),
  );
}
