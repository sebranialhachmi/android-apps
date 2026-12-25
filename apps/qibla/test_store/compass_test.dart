// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطة البوصلة: حساسات وهمية تعطي اتجاه القبلة من الرياض.
// تستعمل ربطًا باسم آخر حتى تعمل البوصلة كما في الهاتف (التطبيق يوقفها داخل الاختبارات).
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qibla/config.dart';

import '../../../tools/store_shots/shots.dart';
import 'shell.dart';

const app = 'qibla';

class ShotBinding extends AutomatedTestWidgetsFlutterBinding {}

void main() {
  ShotBinding();
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('compass shot', (tester) async {
    setupShotView(tester);
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('dev.fluttercommunity.plus/sensors/method'), (_) async => null);
    m.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    final s = await sample();
    final heading = s.qibla + 1.5; // الهاتف باتجاه القبلة تقريبًا
    final a = heading * math.pi / 180;
    void feed(String name, List<double> v) => m.setMockStreamHandler(
          EventChannel('dev.fluttercommunity.plus/sensors/$name'),
          MockStreamHandler.inline(onListen: (_, sink) => sink.success([...v, 0.0])),
        );
    feed('accelerometer', [0, 0, 9.8]);
    feed('magnetometer', [-30 * math.sin(a), 30 * math.cos(a), -40]);

    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: Shell(s: s, tab: 1))));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '02_qibla');
  });
}
