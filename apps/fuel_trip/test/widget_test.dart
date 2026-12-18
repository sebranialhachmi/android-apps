import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuel_trip/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('تكلفة الرحلة من مسار جاهز', (tester) async {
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
    await tester.ensureVisible(find.text('الرياض ← الدمام'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الرياض ← الدمام'));
    await tester.pumpAndSettle();
    // 410 كم ÷ 12 كم/لتر × 2.18 = 74.48
    expect(find.text('74.48 ر.س'), findsOneWidget);
    await tester.tap(find.text('سجل التعبئة'));
    await tester.pumpAndSettle();
    expect(find.text('سجّل أول تعبئة'), findsOneWidget);
  });
}
