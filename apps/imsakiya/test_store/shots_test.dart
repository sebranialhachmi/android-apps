// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لإمساكية رمضان. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imsakiya/config.dart';
import 'package:imsakiya/pages/calc_settings_page.dart';
import 'package:imsakiya/pages/duas_tab.dart';
import 'package:imsakiya/pages/khatma_tab.dart';
import 'package:imsakiya/pages/table_tab.dart';
import 'package:imsakiya/pages/today_tab.dart';
import 'package:imsakiya/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'imsakiya';

/// اليوم 12 من رمضان 1448 في الرياض، الساعة 2:20 ظهرًا (11:20 UTC).
final ramadanNow = DateTime.utc(2027, 2, 19, 11, 17, 34);

/// نفس هيكل RootPage، لكن بوقت ثابت داخل رمضان حتى يظهر العد التنازلي للإفطار.
class Shell extends StatelessWidget {
  const Shell({super.key, required this.s, required this.tab});
  final AppState s;
  final int tab;

  @override
  Widget build(BuildContext context) {
    const titles = ['إمساكية رمضان', 'الإمساكية كاملة', 'ختمتي', 'أحاديث وأدعية'];
    return AdScaffold(
      appBar: AppBar(
        title: Text(titles[tab]),
        actions: [
          IconButton(
            tooltip: 'المدينة وطريقة الحساب',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CalcSettingsPage(state: s))),
          ),
          SettingsButton(config: appConfig),
        ],
      ),
      body: switch (tab) {
        0 => TodayTab(state: s, now: ramadanNow),
        1 => TableTab(state: s, now: ramadanNow),
        2 => KhatmaTab(state: s),
        _ => const DuasTab(),
      },
      bottomBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (_) {},
        destinations: const [
          NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer_rounded), label: 'اليوم'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'الإمساكية'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'ختمتي'),
          NavigationDestination(icon: Icon(Icons.format_quote_outlined), selectedIcon: Icon(Icons.format_quote_rounded), label: 'أدعية'),
        ],
      ),
    );
  }
}

Future<AppState> sample() async {
  SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true});
  LocalStore.resetForTests();
  final s = AppState(await LocalStore.open());
  s.place = const Place(name: 'الرياض', lat: 24.7136, lng: 46.6753, utcOffset: 3, country: 'SA');
  s.methodId = 'umm_alqura';
  s.suhoorReminder = true;
  s.iftarReminder = true;
  for (var i = 0; i < 11; i++) {
    s.juz[i] = true;
  }
  s.khatmas = 1;
  await s.save();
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
    Future<void> show(int tab) async {
      await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: Shell(key: ValueKey(tab), s: s, tab: tab))));
      await tester.pumpAndSettle();
    }

    await show(0);
    await precacheAll(tester);
    await takeShot(tester, app, '01_today');
    await show(1);
    await takeShot(tester, app, '02_table');
    await show(2);
    await takeShot(tester, app, '03_khatma');
    await show(3);
    await takeShot(tester, app, '04_duas');
    await show(0);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -420));
    await takeShot(tester, app, '05_settings');
  });
}
