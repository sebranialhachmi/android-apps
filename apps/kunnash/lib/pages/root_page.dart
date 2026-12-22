import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../data/app_data.dart';
import 'activity_tab.dart';
import 'debts_tab.dart';
import 'home_tab.dart';
import 'more_tab.dart';
import 'subs_page.dart';
import 'pot_pages.dart';
import 'setup_page.dart';
import 'txn_sheet.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key, required this.data});
  final AppData data;

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final n = await widget.data.ensureSalary(DateTime.now());
      if (n > 0 && mounted) showSnack(context, tr('أضفت راتبك الشهري إلى رصيدك', 'Your monthly salary was added to your balance'));
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        if (!d.isSetUp) return SetupPage(data: d, onDone: () => setState(() {}));
        final titles = [
          appConfig.name,
          tr('مصاريفي', 'My spending'),
          tr('الحصالة والصناديق', 'Savings & pots'),
          tr('الديون', 'Debts'),
          tr('اشتراكاتي', 'Subscriptions'),
        ];
        final fab = switch (_tab) {
          1 => FloatingActionButton(
            tooltip: tr('تسجيل جديد', 'New entry'),
            onPressed: () => showTxnSheet(context, d),
            child: const Icon(Icons.add_rounded),
          ),
          2 => FloatingActionButton(
            tooltip: tr('صندوق جديد', 'New pot'),
            onPressed: () => showNewPotSheet(context, d),
            child: const Icon(Icons.add_rounded),
          ),
          3 => FloatingActionButton.extended(
            onPressed: () => showPersonSheet(context, d),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(tr('شخص', 'Person')),
          ),
          4 => FloatingActionButton.extended(
            onPressed: () => showSubSheet(context, d),
            icon: const Icon(Icons.add_rounded),
            label: Text(tr('اشتراك', 'Add')),
          ),
          _ => null,
        };
        return AdScaffold(
          appBar: AppBar(
            title: Text(titles[_tab]),
            actions: [
              const ThemeToggleButton(),
              IconButton(
                tooltip: tr('حسابي والمزيد', 'Account & more'),
                icon: const Icon(Icons.account_circle_rounded),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MorePage(data: d))),
              ),
            ],
          ),
          floatingActionButton: fab,
          bottomBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: tr('الرئيسية', 'Home'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.receipt_long_outlined),
                selectedIcon: const Icon(Icons.receipt_long_rounded),
                label: tr('مصاريفي', 'Spending'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.savings_outlined),
                selectedIcon: const Icon(Icons.savings_rounded),
                label: tr('الحصالة', 'Savings'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.handshake_outlined),
                selectedIcon: const Icon(Icons.handshake_rounded),
                label: tr('الديون', 'Debts'),
              ),
              NavigationDestination(
                icon: const Icon(Icons.autorenew_outlined),
                selectedIcon: const Icon(Icons.autorenew_rounded),
                label: tr('اشتراكاتي', 'Subscriptions'),
              ),
            ],
          ),
          body: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              0 => HomeTab(data: d, onGoTo: (i) => setState(() => _tab = i)),
              1 => ActivityTab(data: d),
              2 => PotsTab(data: d),
              3 => DebtsTab(data: d),
              _ => SubsTab(data: d),
            },
          ),
        );
      },
    );
  }
}
