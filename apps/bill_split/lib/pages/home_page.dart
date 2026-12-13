import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../models.dart';
import '../store.dart';
import 'group_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final GroupStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<Group> _groups = widget.store.load();

  Future<void> _newGroup() async {
    final g = await showGroupDialog(context);
    if (g == null) return;
    setState(() => _groups.insert(0, g));
    await widget.store.save(_groups);
    if (mounted) await _open(g);
  }

  Future<void> _open(Group g) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GroupPage(group: g, onChanged: () => widget.store.save(_groups))),
    );
    setState(() {});
    AdsService.instance.showInterstitialAtBreak();
  }

  Future<void> _delete(Group g) async {
    final ok = await confirmDialog(context,
        title: 'حذف "${g.name}"؟', message: 'ستُحذف كل مصاريف المجموعة.', confirmText: 'حذف', destructive: true);
    if (!ok) return;
    setState(() => _groups.remove(g));
    await widget.store.save(_groups);
  }

  @override
  Widget build(BuildContext context) {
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
        onPressed: _newGroup,
        icon: const Icon(Icons.group_add_outlined),
        label: const Text('مجموعة'),
      ),
      body: _groups.isEmpty
          ? const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد مجموعات',
              subtitle: 'أنشئ مجموعة لرحلة أو استراحة أو سكن مشترك، وسجّل من دفع ماذا.',
            )
          : ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
              for (final g in _groups)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(g.name.isEmpty ? '؟' : g.name.characters.first)),
                    title: Text(g.name),
                    subtitle: Text('${g.members.length} أشخاص · ${g.expenses.length} مصروف'),
                    trailing: Text(Fmt.money(g.total, g.currency)),
                    onTap: () => _open(g),
                    onLongPress: () => _delete(g),
                  ),
                ),
            ]),
    );
  }
}

Future<Group?> showGroupDialog(BuildContext context) async {
  final name = TextEditingController();
  final members = TextEditingController();
  var currency = currencies.first;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: const Text('مجموعة جديدة'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم المجموعة', hintText: 'رحلة أبها')),
            TextField(
              controller: members,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(labelText: 'الأشخاص', hintText: 'اسم في كل سطر، أو افصل بفاصلة'),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: currency,
              decoration: const InputDecoration(labelText: 'العملة'),
              items: [for (final c in currencies) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => set(() => currency = v ?? currency),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إنشاء')),
        ],
      ),
    ),
  );
  final list = parseMembers(members.text);
  if (ok != true || list.length < 2) {
    if (ok == true && context.mounted) showSnack(context, 'أضف شخصين على الأقل');
    return null;
  }
  return Group(name: name.text.trim().isEmpty ? 'مجموعة' : name.text.trim(), members: list, currency: currency);
}

List<String> parseMembers(String text) => text
    .split(RegExp(r'[\n,،]'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toSet()
    .toList();
