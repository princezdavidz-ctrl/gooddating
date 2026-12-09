import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/features/devotionals/presentation/devotionals_screen.dart';
void main(){
 testWidgets('devotional list is displayed',(tester)async{await tester.pumpWidget(const MaterialApp(home:DevotionalsScreen()));expect(find.text('Daily reflections'),findsOneWidget);expect(find.text('Love that is patient'),findsOneWidget);});
 testWidgets('reading opens reflection and prayer',(tester)async{tester.view.physicalSize=const Size(800,1400);tester.view.devicePixelRatio=1;addTearDown(tester.view.resetPhysicalSize);addTearDown(tester.view.resetDevicePixelRatio);await tester.pumpWidget(const MaterialApp(home:DevotionalsScreen()));await tester.tap(find.text('Read devotional').first);await tester.pumpAndSettle();expect(find.text('Devotional'),findsOneWidget);expect(find.text('Reflect'),findsOneWidget);expect(find.text('Prayer'),findsOneWidget);});
 testWidgets('save devotional toggles bookmark',(tester)async{await tester.pumpWidget(const MaterialApp(home:DevotionalsScreen()));await tester.tap(find.byTooltip('Save devotional').first);await tester.pump();expect(find.byTooltip('Remove saved'),findsOneWidget);});
}