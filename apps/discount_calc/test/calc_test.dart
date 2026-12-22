import 'package:app_core/app_core.dart';
import 'package:discount_calc/calc.dart';
import 'package:discount_calc/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('الحسابات', () {
    final r = discount(200, 50, extraPct: 20, taxPct: 19);
    expect(r.afterDiscount, 80);
    expect(r.saved, 120);
    expect(r.total, closeTo(95.2, 1e-9));
    expect(percentOf(15, 200), 30);
    expect(whatPercent(30, 120), 25);
    expect(change(80, 100), 25);
    expect(change(100, 80), -20);
    expect(originalFrom(75, 25), 100);
  });

  testWidgets('السعر بعد الخصم على الشاشة', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    Fmt.currency = 'د.ج';
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store))));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'السعر الأصلي'), '1000');
    await tester.tap(find.text('30%'));
    await tester.pumpAndSettle();
    expect(find.text('700 د.ج'), findsWidgets);
    await tester.tap(find.text('النسبة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التغيّر'));
    await tester.pumpAndSettle();
  });
}
