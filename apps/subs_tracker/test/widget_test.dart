import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:subs_tracker/pages/home_page.dart';
import 'package:subs_tracker/store.dart';

void main() {
  testWidgets('إضافة اشتراك من القائمة الجاهزة وظهور المجموع', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    LocalStore.resetForTests();
    final store = SubsStore(await LocalStore.open());
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: HomePage(store: store)),
    ));
    expect(find.text('لا توجد اشتراكات'), findsOneWidget);

    await tester.tap(find.text('اشتراك'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Netflix'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).at(1), '٤٩');
    await tester.ensureVisible(find.text('حفظ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('Netflix'), findsOneWidget);
    expect(find.text('49 ر.س'), findsOneWidget); // في الشهر
    expect(find.text('588 ر.س'), findsOneWidget); // في السنة
    expect(store.load().single.amount, 49);
  });
}
