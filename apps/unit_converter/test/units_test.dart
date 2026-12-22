import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unit_converter/pages/home_page.dart';
import 'package:unit_converter/units.dart';

void main() {
  test('التحويلات', () {
    expect(convert(categoryOf('length'), 1, 'km', 'm'), 1000);
    expect(convert(categoryOf('area'), 1, 'feddan', 'm2'), closeTo(4200.83, 0.001));
    expect(convert(categoryOf('area'), 1, 'feddan', 'qirat'), closeTo(24, 0.01));
    expect(convert(categoryOf('area'), 5000, 'm2', 'dunam'), 5);
    expect(convert(categoryOf('temp'), 100, 'c', 'f'), closeTo(212, 1e-9));
    expect(convert(categoryOf('temp'), 0, 'k', 'c'), closeTo(-273.15, 1e-9));
    expect(convert(categoryOf('speed'), 36, 'kmh', 'ms'), closeTo(10, 1e-9));
    expect(formatNumber(1234567.891), '1,234,567.89');
    expect(formatNumber(0.5), '0.5');
  });

  testWidgets('الشاشة الرئيسية تحوّل وتبدّل الفئة', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2');
    await tester.pumpAndSettle();
    expect(find.text('6.5617'), findsOneWidget); // 2 م = 6.5617 قدم
    await tester.tap(find.text('المساحة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف للمفضلة'));
    await tester.pumpAndSettle();
    expect(find.text('في المفضلة'), findsOneWidget);
    expect(store.getString('favs'), isNotEmpty);
  });
}
