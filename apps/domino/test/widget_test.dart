import 'package:app_core/app_core.dart';
import 'package:domino/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('لعبة فريقين إلى 101 مع حساب الأحجار', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store))));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('ابدأ اللعب'), 200, scrollable: find.byType(Scrollable).first);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ابدأ اللعب'));
    await tester.pumpAndSettle();
    expect(find.text('نحن'), findsOneWidget);
    await tester.tap(find.text('نقاط').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('احسب من الأحجار الباقية'));
    await tester.pumpAndSettle();
    expect(find.text('0 أحجار · 0 نقطة'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '60');
    await tester.scrollUntilVisible(find.text('أضف الجولة'), 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('أضف الجولة'));
    await tester.pumpAndSettle();
    expect(find.text('60'), findsOneWidget);
    expect(store.readMap('current'), isNotNull);
  });
}
