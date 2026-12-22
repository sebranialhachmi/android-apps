import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolbox/pages/home_page.dart';

void main() {
  test('الميلان والاتجاه', () {
    final (r, p) = tiltFrom(0, 0, 9.81);
    expect(r.abs() < 1e-9 && p.abs() < 1e-9, isTrue);
    final (r2, _) = tiltFrom(9.81, 0, 0);
    expect(r2, closeTo(90, 1e-9));
    expect(directionName(0), 'شمال');
    expect(directionName(350), 'شمال');
    expect(directionName(90), 'شرق');
    expect(directionName(225), 'جنوب غرب');
  });

  testWidgets('التنقل بين الأدوات', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({'flutter.tab': 1});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store))));
    await tester.pumpAndSettle();
    expect(find.text('سم'), findsOneWidget);
    await tester.tap(find.text('إنش'));
    await tester.pumpAndSettle();
    expect(store.getBool('ruler_inch'), isTrue);
    await tester.tap(find.text('الكشاف'));
    await tester.pumpAndSettle();
    expect(find.text('ضوء الشاشة'), findsOneWidget);
  });
}
