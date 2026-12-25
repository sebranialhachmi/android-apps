// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لعداد الركعات. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rakat_counter/config.dart';
import 'package:rakat_counter/pages/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'rakat_counter';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await store.setInt('count_${Fmt.date(DateTime.now())}', 3);
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    await tester.pumpAndSettle();

    Future<void> sujood(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.tapAt(const Offset(205, 560));
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.pumpAndSettle();
    }

    await takeShot(tester, app, '02_home');

    await tester.tap(find.text('الظهر'));
    await tester.pumpAndSettle();
    await sujood(4);
    await takeShot(tester, app, '01_tashahhud');
    await sujood(1);
    await takeShot(tester, app, '03_sajda');
    await sujood(3);
    await takeShot(tester, app, '04_done');
  });
}
