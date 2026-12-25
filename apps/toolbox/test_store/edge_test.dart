// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطة الميزان والهاتف على حافته مائل قليلًا (ملف مستقل حتى يتلقى الحساس قراءة جديدة).
import 'package:app_core/app_core.dart';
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

  testWidgets('level on edge', (tester) async {
    setupShotView(tester);
    mockDevice(accel: [0.42, 9.79, 0.35]);
    SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true, 'flutter.tab': 0});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    await takeShot(tester, app, '02_level_edge');
  });
}
