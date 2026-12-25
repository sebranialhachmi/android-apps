// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر للمسبحة. التشغيل: flutter test test_store
import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tasbih/config.dart';
import 'package:tasbih/pages/home_page.dart';
import 'package:tasbih/tasbih.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'tasbih';

Future<LocalStore> sample({required int dhikr, required int target, required int count}) async {
  final now = DateTime.now();
  final stats = DayStats();
  const perDay = [180, 240, 133, 300, 210, 99, 265, 170, 330, 200, 150, 120];
  for (var i = 0; i < perDay.length; i++) {
    stats.add(DateTime(now.year, now.month, now.day - i), perDay[i]);
  }
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.lang': 'ar',
    'app_core.theme': 'light',
    'dhikr': dhikr,
    'target': target,
    'count': count,
    'haptic': true,
    'stats': jsonEncode(stats.toJson()),
    'custom': jsonEncode([
      {'t': 'سبحان الله وبحمده، سبحان الله العظيم'},
    ]),
  });
  LocalStore.resetForTests();
  return LocalStore.open();
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  Future<void> open(WidgetTester tester, LocalStore s, String key) async {
    await tester.pumpWidget(shotFrame(CoreApp(key: ValueKey(key), config: appConfig, home: HomePage(store: s))));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    var s = await sample(dhikr: 0, target: 33, count: 20);
    await open(tester, s, 'a');
    await tester.tap(find.text('من 33'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '01_counter');

    s = await sample(dhikr: 4, target: 100, count: 167);
    await open(tester, s, 'b');
    await tester.drag(find.byType(ListView).first, const Offset(300, 0));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_rounds');

    await tester.tap(find.text('الهدف 100'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_target');
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    s = await sample(dhikr: 9, target: 100, count: 45);
    await open(tester, s, 'c');
    await takeShot(tester, app, '04_long');

    await tester.scrollUntilVisible(find.text('ذكر'), 300,
        scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ذكر'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'اللهم إنك عفو تحب العفو فاعف عني');
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_add');
  });
}
