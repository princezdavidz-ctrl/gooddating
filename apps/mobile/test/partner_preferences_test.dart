import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/onboarding/presentation/partner_preferences.dart';

void main() {
  testWidgets('partner preferences displays compatibility sections', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: PartnerPreferencesFlow()));
    expect(find.text('Age range'), findsOneWidget);
    expect(find.text('Christian denomination'), findsOneWidget);
    expect(find.text('Faith compatibility'), findsOneWidget);
    expect(find.text('Relationship intention'), findsOneWidget);
    expect(find.text('Save preferences'), findsOneWidget);
  });

  testWidgets('partner preferences allows choosing marriage intention', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: PartnerPreferencesFlow()));
    expect(find.text('Marriage'), findsOneWidget);
    expect(find.text('A serious relationship leading to marriage'), findsOneWidget);
  });
}
