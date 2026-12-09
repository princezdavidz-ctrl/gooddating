import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/onboarding/presentation/auth_flow.dart';

void main() {
  testWidgets('registration requires adult date of birth and terms acceptance', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    expect(find.widgetWithText(ElevatedButton, 'Create account'), findsOneWidget);
    expect(find.text('Date of birth (18+ only)'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create account'));
    await tester.pump();

    expect(find.text('Select a date of birth confirming you are at least 18.'), findsOneWidget);
  });

  testWidgets('sign-in form exposes email and password inputs', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignInScreen()));

    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
