// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر للقبلة ومواقيت الصلاة.
// التشغيل بتوقيت الرياض حتى تُحسب الأوقات صحيحة: TZ=Asia/Riyadh flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qibla/config.dart';

import '../../../tools/store_shots/shots.dart';
import 'shell.dart';

const app = 'qibla';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final s = await sample();
    final n = DateTime.now();
    final now = DateTime(n.year, n.month, n.day, 13, 41, 18);
    Future<void> show(int tab) async {
      await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: Shell(key: ValueKey(tab), s: s, tab: tab, now: now))));
      await tester.pumpAndSettle();
    }

    await show(0);
    await precacheAll(tester);
    await takeShot(tester, app, '01_prayers');
    await show(2);
    await takeShot(tester, app, '03_month');
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await takeShot(tester, app, '04_alerts');
    await tester.drag(find.byType(ListView).last, const Offset(0, 800));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اضغط لتغيير المدينة'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '05_city');
  });
}
