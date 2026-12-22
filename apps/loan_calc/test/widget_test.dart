import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calc/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('القسط يظهر بالقيم الافتراضية', (tester) async {
    Fmt.currency = 'ر.س';
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    await tester.pumpAndSettle();
    // 100000 × (1 + 4.5% × 5) ÷ 60 = 2041.67
    expect(find.text('2,041.67 ر.س'), findsOneWidget);
    await tester.dragUntilVisible(find.text('جدول السداد'), find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('جدول السداد'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });
}
