import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../state.dart';
import 'month_tab.dart';
import 'place_page.dart';
import 'prayers_tab.dart';
import 'qibla_tab.dart';
import 'settings_page.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.state});
  final AppState state;

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    if (!isRunningTests) widget.state.rescheduleAlerts();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        if (s.place == null) return PlacePicker(state: s, firstRun: true);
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
            0 => PrayersTab(state: s),
            1 => QiblaTab(state: s),
            _ => MonthTab(state: s),
          },
          bottomBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.access_time_outlined), selectedIcon: Icon(Icons.access_time_filled_rounded), label: 'الصلاة'),
              NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'القبلة'),
              NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'الشهر'),
            ],
          ),
        );
      },
    );
  }
}
