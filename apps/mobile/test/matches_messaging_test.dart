import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/features/discovery/presentation/discovery_screen.dart';
import 'package:covenant/features/matching/presentation/matches_screen.dart';
import 'package:covenant/features/messaging/presentation/conversations_screen.dart';

CovenantMemberProfile member() => const CovenantMemberProfile(
  id: 'member-1', firstName: 'Grace', age: 28, city: 'Nairobi',
  denomination: 'Anglican', bio: 'Seeking a relationship rooted in faith.',
  faithValues: ['Prayer', 'Kindness'],
);

void main() {
  testWidgets('matches screen shows an honest empty state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: MatchesScreen())));
    expect(find.text('Your matches'), findsOneWidget);
    expect(find.textContaining('mutual match'), findsOneWidget);
  });

  testWidgets('match record opens mutual connection detail', (tester) async {
    final match = CovenantMatch(id: 'match-1', profile: member(), matchedAt: DateTime(2026, 1, 1));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: MatchesScreen(matches: [match]))));
    await tester.tap(find.text('Grace, 28'));
    await tester.pumpAndSettle();
    expect(find.text('You and Grace like each other'), findsOneWidget);
  });

  testWidgets('conversation list shows empty state by default', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ConversationsScreen())));
    expect(find.text('Your conversations'), findsOneWidget);
  });

  testWidgets('chat composer appends a local message', (tester) async {
    final conversation = CovenantConversation(
      id: 'conversation-1', member: member(), updatedAt: DateTime(2026, 1, 1),
    );
    await tester.pumpWidget(MaterialApp(home: ChatScreen(conversation: conversation)));
    await tester.enterText(find.byType(TextField), 'Hello Grace');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    expect(find.text('Hello Grace'), findsOneWidget);
    expect(find.textContaining('Sending locally'), findsOneWidget);
  });

  testWidgets('chat exposes block and report safety actions', (tester) async {
    final conversation = CovenantConversation(
      id: 'conversation-1', member: member(), updatedAt: DateTime(2026, 1, 1),
    );
    await tester.pumpWidget(MaterialApp(home: ChatScreen(conversation: conversation)));
    await tester.tap(find.byTooltip('Safety options'));
    await tester.pumpAndSettle();
    expect(find.text('Block member'), findsOneWidget);
    expect(find.text('Report member'), findsOneWidget);
  });
}
