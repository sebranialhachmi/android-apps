import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import 'bac_tab.dart';
import 'bem_tab.dart';
import 'gpa_tab.dart';
import 'term_tab.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.store});
  final LocalStore store;

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  late int tab = widget.store.getInt('tab');

  @override
  Widget build(BuildContext context) {
    const titles = ['معدل البكالوريا', 'معدل البيام', 'معدل الفصل', 'المعدل الجامعي'];
    return AdScaffold(
      appBar: AppBar(title: Text(titles[tab]), actions: [SettingsButton(config: appConfig)]),
      body: switch (tab) {
        0 => BacTab(store: widget.store),
        1 => BemTab(store: widget.store),
        2 => TermTab(store: widget.store),
        _ => GpaTab(store: widget.store),
      },
      bottomBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) {
          widget.store.setInt('tab', i);
          setState(() => tab = i);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.workspace_premium_outlined), selectedIcon: Icon(Icons.workspace_premium_rounded), label: 'البكالوريا'),
          NavigationDestination(icon: Icon(Icons.school_outlined), selectedIcon: Icon(Icons.school_rounded), label: 'البيام'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'الفصل'),
          NavigationDestination(icon: Icon(Icons.account_balance_outlined), selectedIcon: Icon(Icons.account_balance_rounded), label: 'الجامعة'),
        ],
      ),
    );
  }
}
