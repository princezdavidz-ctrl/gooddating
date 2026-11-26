import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/features/notifications/presentation/notifications_screen.dart';

void main(){
 testWidgets('shows notification empty state', (tester) async {
  await tester.pumpWidget(const MaterialApp(home:NotificationsScreen()));
  expect(find.text('You’re all caught up'),findsOneWidget);
 });
 testWidgets('renders notification and mark read action', (tester) async {
  final item=CovenantNotification(id:'1',title:'New message',message:'A member sent a message.',type:CovenantNotificationType.message,createdAt:DateTime(2026),read:false);
  await tester.pumpWidget(MaterialApp(home:NotificationsScreen(initialNotifications:[item])));
  expect(find.text('New message'),findsOneWidget);
  expect(find.text('Read all'),findsOneWidget);
  await tester.tap(find.text('Read all'));await tester.pump();
  expect(find.text('Read all'),findsNothing);
 });
 testWidgets('notification category filter works', (tester) async {
  final items=[
   CovenantNotification(id:'1',title:'New message',message:'Message body',type:CovenantNotificationType.message,createdAt:DateTime(2026)),
   CovenantNotification(id:'2',title:'New match',message:'Match body',type:CovenantNotificationType.match,createdAt:DateTime(2026)),
  ];
  await tester.pumpWidget(MaterialApp(home:NotificationsScreen(initialNotifications:items)));
  await tester.tap(find.text('Matches'));await tester.pump();
  expect(find.text('New match'),findsOneWidget);expect(find.text('New message'),findsNothing);
 });
 testWidgets('opens notification settings', (tester) async {
  await tester.pumpWidget(const MaterialApp(home:NotificationsScreen()));
  await tester.tap(find.byTooltip('Notification settings'));await tester.pumpAndSettle();
  expect(find.text('Notification settings'),findsOneWidget);
  expect(find.text('Match notifications'),findsOneWidget);
 });
}