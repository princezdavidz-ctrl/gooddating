import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/dashboard/presentation/covenant_dashboard.dart';

void main() {
  testWidgets('dashboard shows welcome content and five navigation destinations', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CovenantDashboard()));
    expect(find.text('Welcome to Covenant'), findsOneWidget);
    expect(find.text('Your activity'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')), findsOneWidget);
    expect(find.text('Discover'), findsOneWidget);
    expect(find.text('Matches'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('bottom navigation opens discover and matches pages', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CovenantDashboard()));
    await tester.tap(find.text('Discover').last);
    await tester.pumpAndSettle();
    expect(find.text('Discover with intention'), findsOneWidget);

    await tester.tap(find.text('Matches').last);
    await tester.pumpAndSettle();
    expect(find.text('Your matches'), findsOneWidget);
  });

  testWidgets('drawer opens extra app destinations', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CovenantDashboard()));
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    expect(find.text('Devotionals'), findsOneWidget);
    expect(find.text('Safety centre'), findsOneWidget);
    expect(find.text('Subscription'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
