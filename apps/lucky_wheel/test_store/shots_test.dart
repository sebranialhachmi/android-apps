// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لعجلة القرعة. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucky_wheel/config.dart';
import 'package:lucky_wheel/pages/home_page.dart';
import 'package:lucky_wheel/wheel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'lucky_wheel';

Future<LocalStore> sample() async {
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.lang': 'ar',
    'app_core.theme': 'light',
  });
  LocalStore.resetForTests();
  final s = await LocalStore.open();
  await s.writeList('lists', [
    WheelList(id: 'food', name: 'وش نتغدى اليوم؟', items: ['كبسة', 'مندي', 'برجر', 'بيتزا', 'شاورما', 'سمك', 'مطبق', 'سلطة']),
    WheelList(id: 'pay', name: 'مين يدفع الحساب؟', items: ['أحمد', 'خالد', 'سارة', 'فهد', 'نورة', 'سعد']),
    WheelList(id: 'trip', name: 'وين نطلع الويكند؟', items: ['البحر', 'البر', 'المول', 'الاستراحة']),
  ].map((e) => e.toJson()).toList());
  await s.setString('current', 'food');
  return s;
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final s = await sample();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: s))));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    Future<void> spin() async {
      await tester.tap(find.text('لفّ'));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    await spin();
    await takeShot(tester, app, '02_result');
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle();
    await takeShot(tester, app, '01_wheel');

    // إخراج الفائز بعد كل لفّة
    await tester.tap(find.text('مين يدفع الحساب؟'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await spin();
      await tester.tap(find.text('إخراجه والتالي'));
      await tester.pumpAndSettle();
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_remove');
    await tester.tap(find.text('إرجاع كل الأسماء'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('قرعة بعدة فائزين'));
    await tester.tap(find.text('قرعة بعدة فائزين'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اسحب الآن'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_draw');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('تعديل القائمة'));
    await tester.tap(find.text('تعديل القائمة'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_edit');
  });
}
