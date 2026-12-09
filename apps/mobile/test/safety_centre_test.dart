import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/app/app_theme.dart';
import 'package:covenant/features/safety/presentation/safety_centre_screen.dart';

void main() {
  testWidgets('safety centre presents core protection guidance', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: CovenantTheme.light,
      home: const SafetyCentreScreen(),
    ));

    expect(find.text('Your safety comes first'), findsOneWidget);
    expect(find.text('Protect your information'), findsOneWidget);
    expect(find.text('Before meeting or calling'), findsOneWidget);
    expect(find.text('Report concerning behavior'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Block'), 300);
    expect(find.text('Block'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Privacy and consent'), 300);
    expect(find.text('Privacy and consent'), findsOneWidget);
    expect(find.text('If you are in immediate danger'), findsOneWidget);
  });
}
