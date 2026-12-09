import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:covenant/app/app_theme.dart';
import 'package:covenant/features/discovery/presentation/discovery_screen.dart';
import 'package:covenant/features/messaging/presentation/conversations_screen.dart';

void main() {
  const member = CovenantMemberProfile(id: 'm1', firstName: 'Grace', age: 28, city: 'Nairobi',
    denomination: 'Anglican', bio: 'Faith and kindness matter.', faithValues: ['Prayer']);

  testWidgets('conversation list empty state is shown by default', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ConversationsScreen())));
    expect(find.text('Your conversations'), findsOneWidget);
  });

  testWidgets('chat displays prototype notice and locally composed message', (tester) async {
    final conversation = CovenantConversation(id: 'c1', member: member, updatedAt: DateTime(2026, 1, 1));
    await tester.pumpWidget(MaterialApp(theme: CovenantTheme.light, home: ChatScreen(conversation: conversation)));
    expect(find.textContaining('Messages stay on this device'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Hello Grace');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pump();
    expect(find.text('Hello Grace'), findsOneWidget);
    expect(find.textContaining('Sending locally'), findsOneWidget);
  });

  testWidgets('safety menu offers block and report actions', (tester) async {
    final conversation = CovenantConversation(id: 'c1', member: member, updatedAt: DateTime(2026, 1, 1));
    await tester.pumpWidget(MaterialApp(theme: CovenantTheme.light, home: ChatScreen(conversation: conversation)));
    await tester.tap(find.byTooltip('Safety options'));
    await tester.pumpAndSettle();
    expect(find.text('Block member'), findsOneWidget);
    expect(find.text('Report member'), findsOneWidget);
  });
}
