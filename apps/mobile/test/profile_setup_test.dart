import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/onboarding/presentation/profile_setup.dart';

void main() {
  testWidgets('profile setup begins with personal profile details', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileSetupFlow()));
    expect(find.text('Tell us about yourself'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('profile setup validates required personal details', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileSetupFlow()));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Enter your name.'), findsOneWidget);
  });
}
