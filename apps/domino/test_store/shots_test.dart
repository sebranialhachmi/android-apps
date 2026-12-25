// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة الدومينو. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:domino/config.dart';
import 'package:domino/domino.dart';
import 'package:domino/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'domino';

Future<LocalStore> sample({Game? current}) async {
  final now = DateTime.now();
  final h1 = Game(names: ['أحمد وخالد', 'فهد وسعد'], target: 100, series: [1, 0], startedAt: now.subtract(const Duration(days: 1)), rounds: [
    Round(winner: 0, points: 35),
    Round(winner: 1, points: 20),
    Round(winner: 0, points: 45, blocked: true),
    Round(winner: 0, points: 25),
  ])
    ..finishedAt = now.subtract(const Duration(days: 1));
  final h2 = Game(names: ['أحمد وخالد', 'فهد وسعد'], target: 100, startedAt: now.subtract(const Duration(days: 2)), rounds: [
    Round(winner: 1, points: 55),
    Round(winner: 0, points: 30),
    Round(winner: 1, points: 50),
  ])
    ..finishedAt = now.subtract(const Duration(days: 2));
  final h3 = Game(names: ['سارة', 'نورة', 'ريم'], target: 150, teams: false, startedAt: now.subtract(const Duration(days: 4)), rounds: [
    Round(winner: 2, points: 60),
    Round(winner: 0, points: 40),
    Round(winner: 2, points: 55),
    Round(winner: 1, points: 30),
    Round(winner: 2, points: 40),
  ])
    ..finishedAt = now.subtract(const Duration(days: 4));
  final h4 = Game(names: ['عمر', 'ماجد'], target: 200, teams: false, startedAt: now.subtract(const Duration(days: 6)), rounds: [
    Round(winner: 0, points: 70),
    Round(winner: 1, points: 65),
    Round(winner: 0, points: 80),
    Round(winner: 1, points: 30),
    Round(winner: 0, points: 55),
  ])
    ..finishedAt = now.subtract(const Duration(days: 6));
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.lang': 'ar',
    'app_core.theme': 'light',
  });
  LocalStore.resetForTests();
  final s = await LocalStore.open();
  await s.writeList('history', [h1.toJson(), h2.toJson(), h3.toJson(), h4.toJson()]);
  await s.writeMap('current', current?.toJson());
  await s.setString('name0', 'أحمد وخالد');
  await s.setString('name1', 'فهد وسعد');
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
    final game = Game(names: ['أحمد وخالد', 'فهد وسعد'], target: 100, series: [2, 1], rounds: [
      Round(winner: 0, points: 25),
      Round(winner: 1, points: 15),
      Round(winner: 0, points: 20),
      Round(winner: 1, points: 30, blocked: true),
      Round(winner: 0, points: 20),
    ]);
    var s = await sample(current: game);
    await open(tester, s, 'a');
    await takeShot(tester, app, '01_game');

    // إضافة جولة مع حساب الأحجار
    await tester.tap(find.text('نقاط').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('احسب من الأحجار الباقية'));
    await tester.pumpAndSettle();
    for (final k in ['6-6', '5-3', '4-2', '6-1']) {
      final p = k.split('-').map(int.parse).toList();
      final tile = find.byWidgetPredicate((w) => w.runtimeType.toString() == 'DominoTile' && (w as dynamic).a == p[1] && (w as dynamic).b == p[0]);
      final alt = find.byWidgetPredicate((w) => w.runtimeType.toString() == 'DominoTile' && (w as dynamic).a == p[0] && (w as dynamic).b == p[1]);
      final f = tile.evaluate().isNotEmpty ? tile : alt;
      await tester.ensureVisible(f.last);
      await tester.tap(f.last);
      await tester.pumpAndSettle();
    }
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, 400));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_tiles');

    // أربعة لاعبين
    final four = Game(names: ['أحمد', 'خالد', 'سارة', 'فهد'], target: 150, teams: false, series: [0, 1, 0, 0], rounds: [
      Round(winner: 0, points: 35),
      Round(winner: 2, points: 50),
      Round(winner: 1, points: 25),
      Round(winner: 2, points: 40),
      Round(winner: 3, points: 30),
      Round(winner: 0, points: 20),
    ]);
    s = await sample(current: four);
    await open(tester, s, 'b');
    await takeShot(tester, app, '03_players');

    // الفائز
    final win = Game(names: ['أحمد وخالد', 'فهد وسعد'], target: 100, series: [2, 1], rounds: [
      Round(winner: 0, points: 25),
      Round(winner: 1, points: 15),
      Round(winner: 0, points: 20),
      Round(winner: 1, points: 30, blocked: true),
      Round(winner: 0, points: 20),
    ]);
    s = await sample(current: win);
    await open(tester, s, 'c');
    await tester.tap(find.text('نقاط').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '45');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.ensureVisible(find.text('أضف الجولة'));
    await tester.tap(find.text('أضف الجولة'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_winner');
    await tester.tap(find.text('صكة ثانية'));
    await tester.pumpAndSettle();

    // السجل
    await tester.tap(find.byIcon(Icons.history_rounded));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_history');

    // الإعداد
    s = await sample();
    await open(tester, s, 'd');
    await takeShot(tester, app, '06_setup');
  });
}
