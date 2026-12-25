// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لتطبيق كم باقي. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:countdown_days/config.dart';
import 'package:countdown_days/events.dart';
import 'package:countdown_days/pages/home_page.dart';
import 'package:countdown_days/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'countdown_days';

Future<EventStore> sample() async {
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.lang': 'ar',
    'app_core.theme': 'light',
  });
  LocalStore.resetForTests();
  final ls = await LocalStore.open();
  final s = EventStore(ls);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final b = {for (final e in builtInEvents()) e.id: e};
  final events = [
    b['ramadan']!,
    b['fitr']!,
    b['adha']!,
    b['salary']!,
    b['founding_day']!,
    CountdownEvent(id: 'trip', title: 'السفر إلى إسطنبول', repeat: Repeat.once, date: today.add(const Duration(days: 23)), icon: 6),
    CountdownEvent(id: 'wedding', title: 'زواج خالد', repeat: Repeat.once, date: today.add(const Duration(days: 74)), icon: 7),
    CountdownEvent(id: 'exam', title: 'اختبارات نهاية الفصل', repeat: Repeat.once, date: today.add(const Duration(days: 9)), icon: 8),
    CountdownEvent(id: 'bday', title: 'عيد ميلاد سارة', repeat: Repeat.yearly, date: today.add(const Duration(days: 41)), icon: 9),
  ];
  await ls.setBool('seeded', true);
  await s.save(events);
  await s.setPinned('ramadan');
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
    await takeShot(tester, app, '01_home');

    // مناسبة جديدة بالتاريخ الهجري
    await tester.tap(find.text('مناسبة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ليلة السابع والعشرين');
    await tester.tap(find.text('هجري'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.nightlight_round).last);
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_new');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    // مناسبات جاهزة
    await tester.tap(find.byIcon(Icons.auto_awesome));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_presets');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    // تعديل مناسبة بتاريخ محدد
    await tester.tap(find.text('السفر إلى إسطنبول'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_actions');
    await tester.tap(find.text('تعديل'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_edit');
  });
}
