import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/features/settings/presentation/settings_screen.dart';

void main() {
  testWidgets('settings shows privacy, security and account controls', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Show my profile'), findsOneWidget);
    expect(find.text('Appear in discovery'), findsOneWidget);
    expect(find.text('Change password'), findsOneWidget);
    expect(find.text('Blocked members'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
  });

  testWidgets('blocked members starts with an empty state', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.tap(find.text('Blocked members'));
    await tester.pumpAndSettle();
    expect(find.text('No blocked members'), findsOneWidget);
  });

  testWidgets('sign out requires confirmation', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });
}
