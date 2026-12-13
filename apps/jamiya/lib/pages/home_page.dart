import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../models.dart';
import '../store.dart';
import 'edit_sheet.dart';
import 'jamiya_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, this.scheduleOnOpen = true});
  final JamiyaStore store;
  final bool scheduleOnOpen;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<Jamiya> _list = widget.store.load();

  @override
  void initState() {
    super.initState();
    if (widget.scheduleOnOpen) scheduleReminders(_list);
  }

  Future<void> _persist() async {
    await widget.store.save(_list);
    if (widget.scheduleOnOpen) await scheduleReminders(_list);
  }

  Future<void> _add() async {
    final j = await showJamiyaSheet(context);
    if (j == null) return;
    setState(() => _list.insert(0, j));
    await _persist();
    if (j.remind) await Reminders.instance.requestPermission();
  }

  Future<void> _open(Jamiya j) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => JamiyaPage(jamiya: j, onChanged: _persist)));
    if (!_list.contains(j)) return;
    setState(() {});
    AdsService.instance.showInterstitialAtBreak();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AboutSettingsPage(config: appConfig))),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('جمعية'),
      ),
      body: _list.isEmpty
          ? const EmptyState(
              icon: Icons.groups_2_outlined,
              title: 'لا توجد جمعيات',
              subtitle: 'سجّل الأعضاء وترتيب الأدوار والقسط الشهري، وتابع من دفع ومن استلم.',
            )
          : ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
              for (final j in _list) _tile(j, now),
            ]),
    );
  }

  Widget _tile(Jamiya j, DateTime now) {
    final k = j.currentMonth(now);
    final String sub;
    if (k < 0 || k >= j.months) {
      sub = 'انتهت الجمعية';
    } else {
      final d = j.dateOf(k);
      final days = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
      sub = 'الدور ${k + 1}: ${j.members[k]} · ${days == 0 ? 'اليوم' : 'بعد $days يوم'} · دفع ${j.paidCount(k)} من ${j.months}';
    }
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(j.name.isEmpty ? 'ج' : j.name.characters.first)),
        title: Text(j.name),
        subtitle: Text(sub),
        trailing: Text(Fmt.money(j.amount, j.currency)),
        onTap: () => _open(j),
      ),
    );
  }
}
