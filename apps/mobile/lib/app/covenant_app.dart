import 'package:flutter/material.dart';
import 'app_theme.dart';
import '../features/onboarding/presentation/auth_flow.dart';

class CovenantApp extends StatelessWidget {
  const CovenantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Covenant',
      debugShowCheckedModeBanner: false,
      theme: CovenantTheme.light,
      home: const SplashScreen(),
    );
  }
}
