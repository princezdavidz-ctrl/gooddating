import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/calls/presentation/calls_screen.dart';
import 'package:covenant/features/safety/presentation/safety_centre_screen.dart';

void main() {
  testWidgets('calls screen shows empty history state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CallsScreen()));
    expect(find.text('Your call history'), findsOneWidget);
  });
  testWidgets('call setup clarifies service is unavailable', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CallSetupScreen()));
    await tester.tap(find.text('Start a call'));
    await tester.pumpAndSettle();
    expect(find.text('Calling not yet available'), findsOneWidget);
  });
  testWidgets('safety centre displays key safety guidance', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SafetyCentreScreen()));
    expect(find.text('Your safety comes first'), findsOneWidget);
    expect(find.text('Protect your information'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Privacy and consent'), 300);
    expect(find.text('Privacy and consent'), findsOneWidget);
  });
}
