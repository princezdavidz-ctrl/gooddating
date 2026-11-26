import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:covenant/app/app_theme.dart';
import 'package:covenant/features/discovery/presentation/discovery_screen.dart';
import 'package:covenant/features/matching/presentation/matches_screen.dart';

void main() {
  testWidgets('matches screen displays empty state by default', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MatchesScreen())));
    expect(find.text('Your matches'), findsOneWidget);
    expect(find.textContaining('When you and another member like each other'), findsOneWidget);
  });

  testWidgets('match card opens mutual connection detail', (tester) async {
    const profile = CovenantMemberProfile(id: 'm1', firstName: 'Grace', age: 28, city: 'Nairobi',
      denomination: 'Anglican', bio: 'Faith and kindness matter.', faithValues: ['Prayer']);
    final match = CovenantMatch(id: 'match1', profile: profile, matchedAt: DateTime(2026, 1, 1));
    await tester.pumpWidget(MaterialApp(theme: CovenantTheme.light, home: Scaffold(body: MatchesScreen(matches: [match]))));
    expect(find.text('Grace, 28'), findsOneWidget);
    await tester.tap(find.text('Grace, 28'));
    await tester.pumpAndSettle();
    expect(find.text('You and Grace like each other'), findsOneWidget);
  });
}
