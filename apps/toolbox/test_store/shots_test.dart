// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لصندوق الأدوات. التشغيل: flutter test test_store
// هنا: الميزان (الهاتف ممدد على طاولة ومستوٍ) والكشاف، والمسطرة إن أُصلح خط الرسام.
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toolbox/config.dart';
import 'package:toolbox/pages/home_page.dart';

import '../../../tools/store_shots/shots.dart';
import 'common.dart';

const app = 'toolbox';

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    mockDevice(accel: [0.02, -0.01, 9.81]);
    SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true, 'flutter.tab': 0});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    Future<void> tab(String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
    }

    await takeShot(tester, app, '01_level');

    if (painterFontsFixed) {
      await tab('المسطرة');
      await takeShot(tester, app, '04_ruler');
    }

    await tab('الكشاف');
    await tester.tap(find.byIcon(Icons.flashlight_off_rounded).last);
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_torch');
    await tester.tap(find.byIcon(Icons.flashlight_on_rounded).last);
    await tester.pumpAndSettle();
  });
}
