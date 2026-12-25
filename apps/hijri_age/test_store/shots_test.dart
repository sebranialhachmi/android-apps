// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لتطبيق التاريخ الهجري. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_age/config.dart';
import 'package:hijri_age/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'hijri_age';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    SharedPreferences.setMockInitialValues({
      'app_core.onboarded.v1': true,
      'app_core.lang': 'ar',
      'app_core.theme': 'light',
      'birth': DateTime(1995, 8, 14).toIso8601String(),
    });
    LocalStore.resetForTests();
    final s = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: s))));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '01_today');

    await tester.tap(find.text('تحويل'));
    await tester.pumpAndSettle();
    // اختيار يوم آخر في التحويل من هجري إلى ميلادي: 27 رمضان
    await tester.tap(find.widgetWithText(DropdownButtonFormField<int>, 'الشهر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رمضان').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DropdownButtonFormField<int>, 'اليوم'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 20 && find.text('27').evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -150));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('27').last);
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_convert');

    await tester.tap(find.text('العمر'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_age');

    await tester.tap(find.text('تغيير التاريخ'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_picker');
  });
}
