import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/app/app_theme.dart';
import 'package:covenant/features/calls/presentation/calls_screen.dart';

void main() {
  testWidgets('call history shows a clear empty state', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: CovenantTheme.light,
      home: const CallsScreen(),
    ));

    expect(find.text('Your call history'), findsOneWidget);
    expect(find.textContaining('secure calling is connected'), findsOneWidget);
  });

  testWidgets('call history renders supplied call records', (tester) async {
    final record = CovenantCallRecord(
      id: 'call-1',
      memberName: 'Grace',
      type: CovenantCallType.video,
      status: CovenantCallStatus.completed,
      date: DateTime(2026, 11, 30, 14, 25),
      duration: const Duration(minutes: 18),
    );

    await tester.pumpWidget(MaterialApp(
      theme: CovenantTheme.light,
      home: CallsScreen(records: [record]),
    ));

    expect(find.text('Grace'), findsOneWidget);
    expect(find.text('completed • 30/11/2026 • 14:25'), findsOneWidget);
    expect(find.text('18 min'), findsOneWidget);
  });

  testWidgets('call setup toggles permission preview controls', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: CovenantTheme.light,
      home: const CallSetupScreen(),
    ));

    expect(find.text('Prepare for a safe call'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    await tester.tap(find.text('Start a call'));
    await tester.pumpAndSettle();
    expect(find.text('Calling not yet available'), findsOneWidget);
  });
}
