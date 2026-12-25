// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر للجمعية. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jamiya/config.dart';
import 'package:jamiya/models.dart';
import 'package:jamiya/pages/home_page.dart';
import 'package:jamiya/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'jamiya';

/// جمعية بدأت قبل [monthsAgo] أشهر، بحيث يكون الدور الحالي هو [monthsAgo].
Jamiya make(String name, double amount, List<String> members, int monthsAgo, int day,
    {required int paidNow}) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month - monthsAgo);
  final j = Jamiya(name: name, amount: amount, members: members, startYear: start.year, startMonth: start.month, payDay: day);
  final cur = j.currentMonth(now);
  for (var k = 0; k < cur; k++) {
    for (var i = 0; i < members.length; i++) {
      j.togglePaid(k, i);
    }
    j.received.add(k);
  }
  for (var i = 0; i < paidNow; i++) {
    j.togglePaid(cur, i);
  }
  return j;
}

Future<JamiyaStore> sample() async {
  SharedPreferences.setMockInitialValues({
    'app_core.onboarded.v1': true,
    'app_core.theme': 'light',
    'app_core.lang': 'ar',
    'app_core.currency': 'SAR',
  });
  LocalStore.resetForTests();
  final store = JamiyaStore(await LocalStore.open());
  final day = (DateTime.now().day + 3).clamp(1, 28);
  await store.save([
    make('جمعية العائلة', 1000, ['أحمد', 'خالد', 'سارة', 'فهد', 'نورة', 'عبدالله', 'ريم', 'محمد', 'منى', 'سلطان'], 3, day, paidNow: 7),
    make('جمعية الدوام', 500, ['فيصل', 'ماجد', 'تركي', 'عبدالرحمن', 'سعود', 'ناصر'], 1, day, paidNow: 4),
    make('جمعية الجيران', 300, ['أم خالد', 'أم فهد', 'هيا', 'لطيفة', 'العنود'], 0, day, paidNow: 2),
  ]);
  return store;
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final store = await sample();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store, scheduleOnOpen: false))));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_home');

    Future<void> pop() async {
      tester.state<NavigatorState>(find.byType(Navigator).last).pop();
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('جمعية العائلة'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_detail');

    await pop();
    await tester.tap(find.text('جمعية الدوام'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الدور الحالي'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_month');
    await pop();
    await pop();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    final sheet = find.byType(BottomSheet);
    final fields = find.descendant(of: sheet, matching: find.byType(TextField));
    await tester.enterText(fields.at(0), 'جمعية الأصدقاء');
    await tester.enterText(fields.at(1), '2000');
    await tester.enterText(fields.at(2), 'خالد، سارة، فهد، نورة، أحمد');
    await tester.tap(find.byTooltip('إضافة'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await takeShot(tester, app, '04_new');
  });
}
