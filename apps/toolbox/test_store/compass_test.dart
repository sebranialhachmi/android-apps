// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطة البوصلة باتجاه شمال غرب (ملف مستقل حتى تتلقى البوصلة القراءات أولًا).
// لا تُلتقط حتى يُصلح خط حروف القرص (انظر painterFontsFixed في common.dart).
import 'dart:math' as math;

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

  testWidgets('compass', (tester) async {
    setupShotView(tester);
    const a = 305.0 * math.pi / 180;
    mockDevice(accel: [0.02, -0.01, 9.81], magnet: [-30 * math.sin(a), 30 * math.cos(a), -40]);
    SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true, 'flutter.tab': 2});
    LocalStore.resetForTests();
    final store = await LocalStore.open();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: HomePage(store: store))));
    // تنتظر البوصلة 4 ثوانٍ قبل أن تقرر أن لا حساس، فنتجاوزها.
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    if (painterFontsFixed) await takeShot(tester, app, '05_compass');
    await tester.pumpWidget(shotFrame(const Placeholder()));
    await tester.pump(const Duration(seconds: 10));
  }, skip: !painterFontsFixed);
}
