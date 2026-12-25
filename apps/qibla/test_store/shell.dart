// هيكل RootPage نفسه للقطات المتجر، مع وقت ثابت لتبويب الصلاة.
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:qibla/config.dart';
import 'package:qibla/pages/month_tab.dart';
import 'package:qibla/pages/prayers_tab.dart';
import 'package:qibla/pages/qibla_tab.dart';
import 'package:qibla/pages/settings_page.dart';
import 'package:qibla/state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Shell extends StatelessWidget {
  const Shell({super.key, required this.s, required this.tab, this.now});
  final AppState s;
  final int tab;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    const titles = ['مواقيت الصلاة', 'اتجاه القبلة', 'جدول الشهر'];
    return AdScaffold(
      appBar: AppBar(
        title: Text(titles[tab]),
        actions: [
          IconButton(
            tooltip: 'المدينة والتنبيهات',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PrayerSettingsPage(state: s))),
          ),
          SettingsButton(config: appConfig),
        ],
      ),
      body: switch (tab) {
        0 => PrayersTab(state: s, now: now),
        1 => QiblaTab(state: s),
        _ => MonthTab(state: s),
      },
      bottomBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (_) {},
        destinations: const [
          NavigationDestination(icon: Icon(Icons.access_time_outlined), selectedIcon: Icon(Icons.access_time_filled_rounded), label: 'الصلاة'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'القبلة'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'الشهر'),
        ],
      ),
    );
  }
}

Future<AppState> sample() async {
  SharedPreferences.setMockInitialValues({'app_core.onboarded.v1': true});
  LocalStore.resetForTests();
  final s = AppState(await LocalStore.open());
  s.place = const Place(name: 'الرياض', lat: 24.7136, lng: 46.6753, country: 'SA');
  s.methodId = 'umm_alqura';
  s.alerts = {'fajr', 'dhuhr', 'maghrib', 'isha'};
  await s.save();
  return s;
}
