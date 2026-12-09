import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/onboarding/presentation/partner_preferences.dart';

void main() {
  testWidgets('partner preferences displays compatibility sections', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PartnerPreferencesFlow()));
    expect(find.text('Age range'), findsOneWidget);
    expect(find.text('Christian denomination'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Faith compatibility'), 300);
    expect(find.text('Faith compatibility'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Relationship intention'), 300);
    expect(find.text('Relationship intention'), findsOneWidget);
    expect(find.text('Save preferences'), findsOneWidget);
  });

  testWidgets('partner preferences allows choosing marriage intention', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PartnerPreferencesFlow()));
    await tester.scrollUntilVisible(find.text('Marriage'), 300);
    expect(find.text('Marriage'), findsOneWidget);
    expect(find.text('A serious relationship leading to marriage'), findsOneWidget);
  });
}
