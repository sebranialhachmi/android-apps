// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة الخصم. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:discount_calc/config.dart';
import 'package:discount_calc/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'discount_calc';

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
      'tab': 0,
      'with_tax': true,
      'tax': '15',
    });
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    await tester.pumpAndSettle();
    await precacheAll(tester);

    Future<void> done() async {
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    final list = find.byType(Scrollable).first;
    Future<void> type(String label, String v) async {
      final f = find.widgetWithText(TextField, label);
      await tester.scrollUntilVisible(f, 250, scrollable: list);
      await tester.enterText(f, v);
      await tester.pumpAndSettle();
    }

    Future<void> top() async {
      await tester.drag(list, const Offset(0, 3000));
      await tester.pumpAndSettle();
    }

    await type('السعر الأصلي', '899');
    await tester.tap(find.text('50%'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('خصم إضافي فوق الخصم'));
    await tester.pumpAndSettle();
    await type('الخصم الإضافي', '20');
    await done();
    await top();
    await takeShot(tester, app, '01_discount');

    await tester.drag(list, const Offset(0, -700));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_breakdown');

    Future<void> tab(String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
    }

    await tab('النسبة');
    await type('النسبة', '15');
    await type('العدد', '2400');
    await type('الجزء', '320');
    await type('الكل', '1600');
    await done();
    await top();
    await takeShot(tester, app, '03_percent');

    await tab('التغيّر');
    await type('القديمة', '1200');
    await type('الجديدة', '1500');
    await type('العدد', '850');
    await tester.enterText(find.widgetWithText(TextField, 'النسبة'), '15');
    await type('السعر بعد الخصم', '560');
    await type('الخصم', '30');
    await done();
    await top();
    await takeShot(tester, app, '04_change');
  });
}
