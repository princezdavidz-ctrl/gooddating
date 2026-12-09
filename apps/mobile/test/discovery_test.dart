import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/discovery/presentation/discovery_screen.dart';

const sample = CovenantMemberProfile(
  id: 'member-1',
  firstName: 'Grace',
  age: 29,
  city: 'Nairobi',
  denomination: 'Anglican',
  bio: 'I value faith, kindness and building a purposeful life.',
  faithValues: ['Prayer', 'Family', 'Honesty'],
);

void main() {
  testWidgets('discovery shows empty state when there are no eligible profiles', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: DiscoveryScreen()));
    expect(find.text('No profiles available yet'), findsOneWidget);
    expect(find.text('Filters'), findsOneWidget);
  });

  testWidgets('discovery displays supplied member profile and opens details', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: DiscoveryScreen(profiles: [sample])));
    expect(find.text('Grace, 29'), findsOneWidget);
    expect(find.text('Nairobi • Anglican'), findsOneWidget);
    await tester.tap(find.text('View full profile'));
    await tester.pumpAndSettle();
    expect(find.text('Faith and community'), findsOneWidget);
    expect(find.text('Like this profile'), findsOneWidget);
  });

  testWidgets('like removes profile from current discovery list', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: DiscoveryScreen(profiles: [sample])));
    await tester.tap(find.text('Like').first);
    await tester.pumpAndSettle();
    expect(find.text('Grace, 29'), findsNothing);
    expect(find.text('No profiles available yet'), findsOneWidget);
  });

  testWidgets('pass removes profile from current discovery list', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: DiscoveryScreen(profiles: [sample])));
    await tester.tap(find.text('Pass').first);
    await tester.pumpAndSettle();
    expect(find.text('Grace, 29'), findsNothing);
  });
}
