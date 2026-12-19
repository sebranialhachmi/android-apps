import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../history.dart';
import 'create_tab.dart';
import 'history_tab.dart';
import 'scan_tab.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.history});
  final History history;

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    const titles = ['ماسح QR والباركود', 'السجل', 'أنشئ رمز QR'];
    return AdScaffold(
      appBar: AppBar(title: Text(titles[tab]), actions: [SettingsButton(config: appConfig)]),
      // الكاميرا تعمل فقط في قسم المسح.
      body: switch (tab) {
        0 => ScanTab(history: widget.history),
        1 => HistoryTab(history: widget.history),
        _ => CreateTab(history: widget.history),
      },
      bottomBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.qr_code_scanner_rounded), label: 'مسح'),
          NavigationDestination(icon: Icon(Icons.history_rounded), label: 'السجل'),
          NavigationDestination(icon: Icon(Icons.qr_code_2_rounded), label: 'إنشاء'),
        ],
      ),
    );
  }
}
