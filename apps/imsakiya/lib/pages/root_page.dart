import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../state.dart';
import 'duas_tab.dart';
import 'khatma_tab.dart';
import 'place_page.dart';
import 'calc_settings_page.dart';
import 'table_tab.dart';
import 'today_tab.dart';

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
    if (!isRunningTests) {
      widget.state.rescheduleReminders();
      widget.state.syncWidget();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        if (s.place == null) return PlacePicker(state: s, firstRun: true);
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
            0 => TodayTab(state: s),
            1 => TableTab(state: s),
            2 => KhatmaTab(state: s),
            _ => const DuasTab(),
          },
          bottomBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.timer_outlined), selectedIcon: Icon(Icons.timer_rounded), label: 'اليوم'),
              NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month_rounded), label: 'الإمساكية'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'ختمتي'),
              NavigationDestination(icon: Icon(Icons.format_quote_outlined), selectedIcon: Icon(Icons.format_quote_rounded), label: 'أدعية'),
            ],
          ),
        );
      },
    );
  }
}
