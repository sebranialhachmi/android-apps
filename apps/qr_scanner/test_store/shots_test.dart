// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لماسح QR. التشغيل: flutter test test_store
// الكاميرا لا تعمل في الاختبار (تظهر سوداء)، فنعرض الإنشاء والسجل ونتائج المسح.
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_scanner/config.dart';
import 'package:qr_scanner/content.dart';
import 'package:qr_scanner/history.dart';
import 'package:qr_scanner/pages/root_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'qr_scanner';

Future<History> sample() async {
  SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true});
  LocalStore.resetForTests();
  final h = History(await LocalStore.open());
  final now = DateTime.now();
  DateTime ago(int minutes) => now.subtract(Duration(minutes: minutes));
  // الأقدم أولًا، فالإضافة تضع الأحدث في الأعلى.
  for (final (raw, fmt, at, fav, created) in [
    ('6281000000013', 'EAN-13', ago(60 * 24 * 6), false, false),
    ('https://www.openstreetmap.org', 'QR', ago(60 * 24 * 4), false, true),
    ('https://ar.wikipedia.org/wiki/رمز_الاستجابة_السريعة', 'QR', ago(60 * 24 * 3), false, false),
    ('geo:21.4225,39.8262', 'QR', ago(60 * 24 * 2), false, false),
    ('موعد الاجتماع الخميس الساعة 8 مساءً في المكتب', 'QR', ago(60 * 26), false, false),
    ('6287654321098', 'EAN-13', ago(300), false, false),
    (wifiQr('Cafe_Riyadh_5G', 'Qahwa@2026'), 'QR', ago(95), true, false),
    ('https://www.wikipedia.org', 'QR', ago(12), true, false),
  ]) {
    h.items.insert(0, Scan(raw: raw, at: at, format: fmt, fav: fav, created: created));
  }
  await h.store.writeList('history', h.items.map((e) => e.toJson()).toList());
  return h;
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final h = await sample();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: RootPage(history: h))));
    await tester.pumpAndSettle();
    await precacheAll(tester);

    Future<void> tab(String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
    }

    await tab('السجل');
    await takeShot(tester, app, '02_history');

    await tester.tap(find.text('Cafe_Riyadh_5G'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '03_wifi');
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();

    await tester.tap(find.text('www.wikipedia.org'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '04_link');
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();

    await tab('إنشاء');
    await tester.tap(find.text('واي فاي'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Home_WiFi');
    await tester.enterText(find.byType(TextField).at(1), 'Family#4321');
    await tester.tap(find.text('أنشئ الرمز'));
    await tester.pumpAndSettle();
    await takeShot(tester, app, '01_create');
  });
}
