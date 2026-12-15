import 'package:flutter/foundation.dart' show ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:covenant/app/covenant_app.dart';

void main() {
  testWidgets('Covenant splash screen renders its brand and entry action', (tester) async {
    await tester.pumpWidget(const CovenantApp(initialSession: false));
    expect(find.byKey(const ValueKey('covenant-logo')), findsOneWidget);
    expect(find.text('Covenant'), findsOneWidget);
    expect(find.text('Begin your journey'), findsOneWidget);
    expect(find.text('Faith first. Genuine connection.'), findsOneWidget);
  });
}
