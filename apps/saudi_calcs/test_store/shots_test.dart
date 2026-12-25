// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبات سعودية. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saudi_calcs/config.dart';
import 'package:saudi_calcs/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'saudi_calcs';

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
    });
    Fmt.currency = 'ر.س';
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: const HomePage())));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_home');

    Future<void> back() async {
      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await tester.pumpAndSettle();
    }

    // مكافأة نهاية الخدمة
    await tester.tap(find.text('مكافأة نهاية الخدمة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '12500');
    await tester.pump();
    await tester.tap(find.text('تاريخ المباشرة'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.byType(TextButton)).last);
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '02_eos');
    await back();

    // ضريبة القيمة المضافة
    await tester.tap(find.text('ضريبة القيمة المضافة 15%'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1850');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '03_vat');
    await back();

    // التأمينات
    await tester.tap(find.text('التأمينات وصافي الراتب'));
    await tester.pumpAndSettle();
    final f = find.byType(TextField);
    await tester.enterText(f.at(0), '9000');
    await tester.enterText(f.at(1), '2250');
    await tester.enterText(f.at(2), '800');
    await tester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '04_gosi');
  });
}
