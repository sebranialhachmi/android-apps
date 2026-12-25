// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة التمويل. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calc/config.dart';
import 'package:loan_calc/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'loan_calc';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    SharedPreferences.setMockInitialValues({
      'app_core.onboarded.v1': true,
      'app_core.theme': 'light',
      'app_core.lang': 'ar',
      'app_core.currency': 'SAR',
      // ما يحفظه التطبيق نفسه بعد أن يكتب المستخدم الأرقام.
      'amount': '250000',
      'rate': '3.89',
      'years': '5',
      'fee': '1',
      'reducing': false,
      'salary': '14500',
      'oblig': '1200',
      'dbr': '33.33',
      'a_rate': '4.5',
      'a_years': '5',
    });
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_installment');

    await tester.drag(find.byType(ListView).first, const Offset(0, -520));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_cost');

    await tester.tap(find.text('جدول السداد'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_schedule');
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('كم أقدر أتموّل؟'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_afford');
  });
}
