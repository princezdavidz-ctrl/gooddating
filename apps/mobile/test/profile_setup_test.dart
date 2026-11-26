import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/onboarding/presentation/profile_setup.dart';

void main() {
  testWidgets('profile setup starts with adult eligibility step', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileSetupFlow()));
    expect(find.text('A safe space for adults'), findsOneWidget);
    expect(find.text('Date of birth'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('profile setup prevents continuing without date of birth', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileSetupFlow()));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Please select your date of birth.'), findsOneWidget);
  });
}
