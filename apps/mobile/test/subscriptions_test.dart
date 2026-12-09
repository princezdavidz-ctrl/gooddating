import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/features/subscriptions/presentation/subscriptions_screen.dart';

void main() {
  testWidgets('shows plans and current free plan', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SubscriptionsScreen()));
    expect(find.text('Free'), findsWidgets);
    expect(find.text('Covenant Plus'), findsOneWidget);
    expect(find.text('Current plan: Free'), findsOneWidget);
  });

  testWidgets('upgrade prompts and confirms prototype selection', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SubscriptionsScreen()));
    await tester.tap(find.text('Upgrade'));
    await tester.pumpAndSettle();
    expect(find.text('Upgrade to Covenant Plus?'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Current plan: Covenant Plus'), findsOneWidget);
    expect(find.text('Covenant Plus selected (prototype)'), findsOneWidget);
  });

  testWidgets('billing history initially empty', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: SubscriptionsScreen()));
    expect(find.text('No billing records yet.'), findsOneWidget);
  });
}
