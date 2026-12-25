// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة البلوت. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:baloot/baloot.dart';
import 'package:baloot/config.dart';
import 'package:baloot/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'baloot';
const names = ['أحمد وخالد', 'فهد وسعد'];

List<Round> playing() => [
      Round(20, 10, note: 'صن · كسب المشتري'),
      Round(0, 16, note: 'حكم · خسر المشتري'),
      Round(26, 0, note: 'صن · دبل'),
      Round(11, 7, note: 'حكم · كسب المشتري'),
      Round(0, 44, note: 'صن · كبوت'),
      Round(18, 12, note: 'صن · كسب المشتري'),
      Round(10, 8, note: 'حكم · كسب المشتري'),
      Round(9, 21, note: 'صن · كسب المشتري'),
    ];

Future<LocalStore> sample({Game? current}) async {
  final now = DateTime.now();
  Game past(List<String> n, List<(int, int)> r, int days, {List<int>? series}) =>
      Game(names: n, series: series, startedAt: now.subtract(Duration(days: days)), rounds: [for (final x in r) Round(x.$1, x.$2, note: 'صن · كسب المشتري')]);
  final h = [
    past(names, [(30, 20), (26, 0), (44, 0), (18, 12), (40, 6)], 1, series: [1, 0]),
    past(names, [(10, 16), (0, 52), (20, 10), (16, 70)], 1),
    past(['لنا', 'لهم'], [(26, 0), (30, 40), (52, 0), (16, 10), (32, 0)], 3),
    past(['سارة ونورة', 'ريم وهند'], [(20, 10), (0, 88), (16, 10), (12, 60)], 5),
  ];
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.lang': 'ar',
    'app_core.theme': 'light',
  });
  LocalStore.resetForTests();
  final s = await LocalStore.open();
  await s.writeList('history', [for (final g in h) g.toJson()]);
  await s.writeMap('current', current?.toJson());
  await s.setString('name0', names[0]);
  await s.setString('name1', names[1]);
  return s;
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
    await precacheAll(tester);
  }

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    var s = await sample(current: Game(names: names, series: [1, 1], rounds: playing()));
    await open(tester, s, 'a');
    await takeShot(tester, app, '01_game');

    // جولة جديدة: حكم مع مشاريع
    await tester.tap(find.text('جولة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حكم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دبل'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '11');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final sira = find.widgetWithText(InputChip, 'سرا ');
    await tester.ensureVisible(sira.first);
    await tester.tap(sira.first);
    await tester.pumpAndSettle();
    final baloot = find.widgetWithText(InputChip, 'بلوت ');
    await tester.tap(baloot.first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_hand');

    // الفائز
    s = await sample(current: Game(names: names, series: [1, 1], rounds: playing()));
    await open(tester, s, 'b');
    await tester.tap(find.text('جولة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدخال يدوي'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '64');
    await tester.enterText(find.byType(TextField).at(1), '0');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف الجولة'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_winner');
    await tester.tap(find.text('صكة ثانية'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_history');

    s = await sample();
    await open(tester, s, 'c');
    await takeShot(tester, app, '05_setup');
  });
}
