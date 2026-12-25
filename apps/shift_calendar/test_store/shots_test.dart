// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لتقويم الدوام. التشغيل: flutter test test_store
// نمرر now للصفحة الرئيسية فلا تستدعي الودجت والتذكير عند الفتح (يحتاجان جهازًا حقيقيًا).
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shift_calendar/config.dart';
import 'package:shift_calendar/pages/home_page.dart';
import 'package:shift_calendar/pages/setup_page.dart';
import 'package:shift_calendar/shifts.dart';
import 'package:shift_calendar/store.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'shift_calendar';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final today = dateOnly(DateTime.now());
    DateTime d(int n) => today.add(Duration(days: n));
    final schedule = Schedule(
      pattern: 'DDNNOOOO',
      start: d(-1),
      remind: true,
      remindMinutes: 60,
      overrides: {ymd(d(5)): 'D', ymd(d(9)): 'O'},
      notes: {ymd(d(5)): 'بدّلت مع خالد', ymd(d(9)): 'إجازة سنوية'},
    );
    SharedPreferences.setMockInitialValues({
      'app_core.onboarded.v1': true,
      'app_core.theme': 'light',
      'app_core.lang': 'ar',
    });
    LocalStore.resetForTests();
    final local = await LocalStore.open();
    await local.writeMap('schedule', schedule.toJson());
    final store = ShiftStore(local);

    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store, now: today))));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_home');

    // تعديل يوم: اختيار مبادلة مع ملاحظة
    final target = d(5);
    await tester.tap(find.text('${target.day}').last);
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_day');
    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('نمط الدوام'));
    await tester.pumpAndSettle();
    expect(find.byType(SetupPage), findsOneWidget);
    await takeShot(tester, app, '03_patterns');
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_times');
  });
}
