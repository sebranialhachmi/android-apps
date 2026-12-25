// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لحاسبة الصكة. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:card_scores/config.dart';
import 'package:card_scores/games.dart';
import 'package:card_scores/pages/home_page.dart';
import 'package:card_scores/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'card_scores';

Future<MatchStore> sample() async {
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.lang': 'ar',
    'app_core.theme': 'light',
  });
  LocalStore.resetForTests();
  final s = MatchStore(await LocalStore.open());
  final now = DateTime.now();
  Match done(String preset, PlayMode mode, WinRule rule, int limit, List<String> names, List<List<int>> rounds, int days) =>
      Match(id: 'h$days$preset', presetId: preset, mode: mode, rule: rule, limit: limit, names: names, rounds: rounds, startedAt: now.subtract(Duration(days: days)))
        ..finishedAt = now.subtract(Duration(days: days));
  for (final m in [
    done('screw', PlayMode.players, WinRule.lowestAfterRounds, 5, ['ريم', 'نورة', 'سارة'], [[10, 5, 20], [0, 25, 5], [5, 10, 0], [20, 0, 10], [0, 5, 25]], 6),
    done('konkan', PlayMode.players, WinRule.eliminationAt, 101, ['عمر', 'ماجد', 'سعد'], [[30, 10, 50], [20, 40, 60], [10, 60, 0]], 4),
    done('baloot', PlayMode.teams, WinRule.highestToTarget, 152, ['لنا', 'لهم'], [[26, 0], [44, 16], [52, 30], [32, 10]], 2),
    done('tarneeb', PlayMode.teams, WinRule.highestToTarget, 41, ['أحمد وخالد', 'فهد وسعد'], [[7, 0], [0, 9], [13, 0], [8, 0], [15, 0]], 1),
  ]) {
    await s.addToHistory(m);
  }
  await s.saveCurrent(Match(
    id: 'cur',
    presetId: 'hand',
    mode: PlayMode.players,
    rule: WinRule.lowestAfterRounds,
    limit: 5,
    names: ['أحمد', 'خالد', 'سارة', 'فهد'],
    seriesWins: [1, 0, 2, 0],
    rounds: [
      [-30, 60, 100, 30],
      [60, -60, 30, 100],
      [30, 100, -30, 60],
      [100, 30, 60, -30],
    ],
  ));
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
    await precacheAll(tester);
    await takeShot(tester, app, '01_home');

    await tester.tap(find.text('أكمل صكة هاند'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_match');

    await tester.tap(find.text('جولة جديدة'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '30');
    await tester.enterText(fields.at(1), '200');
    await tester.enterText(fields.at(2), '30');
    await tester.enterText(fields.at(3), '60');
    await tester.tap(find.byIcon(Icons.add_circle).at(2));
    await tester.pumpAndSettle();
    await tester.tap(fields.at(2));
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_round');

    await tester.tap(find.text('حفظ الجولة'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_winner');
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.history));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_history');
  });
}
