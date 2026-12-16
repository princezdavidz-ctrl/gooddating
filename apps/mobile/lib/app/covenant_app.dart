import 'package:flutter/material.dart';

import 'app_theme.dart';
import '../core/network/auth_api_client.dart';
import '../core/storage/covenant_session_store.dart';
import '../features/dashboard/presentation/covenant_dashboard.dart';
import '../features/onboarding/presentation/auth_flow.dart';

final GlobalKey<ScaffoldMessengerState> covenantScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

class CovenantApp extends StatelessWidget {
  const CovenantApp({super.key, this.initialSession});

  /// Test seam. Production leaves this null to restore a secure session.
  final bool? initialSession;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Covenant',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: covenantScaffoldMessengerKey,
      theme: CovenantTheme.light,
      home: CovenantSessionGate(initialSession: initialSession),
    );
  }
}

class CovenantSessionGate extends StatefulWidget {
  const CovenantSessionGate({super.key, this.initialSession});
  final bool? initialSession;

  @override
  State<CovenantSessionGate> createState() => _CovenantSessionGateState();
}

class _CovenantSessionGateState extends State<CovenantSessionGate> {
  static const _apiBaseUrl = String.fromEnvironment(
    'COVENANT_API_BASE_URL',
    defaultValue: 'https://covenant-api-qsx0.onrender.com',
  );
  bool? _signedIn;

  @override
  void initState() {
    super.initState();
    if (widget.initialSession != null) {
      _signedIn = widget.initialSession;
    } else {
      _restoreSession();
    }
  }

  Future<void> _restoreSession() async {
    final client = AuthApiClient(
      baseUrl: _apiBaseUrl,
      sessionStore: CovenantSessionStore(),
    );
    try {
      final restored = await client.restoreSession();
      if (mounted) setState(() => _signedIn = restored);
    } finally {
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_signedIn == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/logo.png',
                width: 52,
                height: 52,
                semanticLabel: 'Covenant logo',
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(color: CovenantColors.burgundy),
            ],
          ),
        ),
      );
    }
    return _signedIn!
        ? CovenantDashboard(
            onSignedOut: () => setState(() => _signedIn = false))
        : const SplashScreen();
  }
}
