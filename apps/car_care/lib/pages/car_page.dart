import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import 'item_sheet.dart';

class CarPage extends StatefulWidget {
  const CarPage({super.key, required this.car, required this.onChanged, required this.onDelete});
  final Car car;
  final Future<void> Function([Set<String> removed]) onChanged;
  final Future<void> Function() onDelete;

  @override
  State<CarPage> createState() => _CarPageState();
}

class _CarPageState extends State<CarPage> {
  Car get c => widget.car;

  Future<void> _updateKm() async {
    final t = TextEditingController(text: '${c.km}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('قراءة العداد'),
        content: TextField(
          controller: t,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'كم'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('حفظ')),
        ],
      ),
    );
    final v = Fmt.parse(t.text);
    if (ok != true || v == null) return;
    setState(() => c.km = v.round());
    await widget.onChanged();
  }

  Future<void> _openItem(MaintItem? item) async {
    final r = await showItemSheet(context, car: c, item: item);
    if (r == null) return;
    setState(() {
      switch (r) {
        case ItemSaved(:final item):
          if (!c.items.contains(item)) c.items.add(item);
        case ItemDone(:final item, :final km, :final cost):
          final now = DateTime.now();
          if (km > c.km) c.km = km;
          item.markDone(now, km);
          c.log.insert(0, LogEntry(now, km, item.title, cost));
        case ItemDeleted(:final item):
          c.items.remove(item);
      }
    });
    await widget.onChanged(r is ItemDeleted ? {r.item.id} : const {});
  }

  Future<void> _deleteCar() async {
    final ok = await confirmDialog(context,
        title: 'حذف ${c.name}؟', message: 'ستُحذف كل البنود والسجل.', confirmText: 'حذف', destructive: true);
    if (!ok) return;
    await widget.onDelete();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 2,
      child: AdScaffold(
        appBar: AppBar(
          title: Text(c.name),
          actions: [
            IconButton(tooltip: 'حذف السيارة', icon: const Icon(Icons.delete_outline), onPressed: _deleteCar),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'المواعيد'), Tab(text: 'السجل')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openItem(null),
          icon: const Icon(Icons.add),
          label: const Text('بند'),
        ),
        body: TabBarView(children: [
          ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
            Card(
              color: scheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.speed),
                title: const Text('العداد'),
                subtitle: const Text('اضغط لتحديث القراءة'),
                trailing: Text('${Fmt.integer(c.km)} كم',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                onTap: _updateKm,
              ),
            ),
            for (final i in c.sorted(now)) _itemTile(i, now),
          ]),
          c.log.isEmpty
              ? const EmptyState(
                  icon: Icons.history,
                  title: 'لا سجل بعد',
                  subtitle: 'عند الضغط على "تم" في أي بند يُحفظ هنا مع العداد والتكلفة.',
                )
              : ListView(padding: const EdgeInsets.all(8), children: [
                  for (final l in c.log)
                    ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(l.title),
                      subtitle: Text('${Fmt.date(l.date)} · ${Fmt.integer(l.km)} كم'),
                      trailing: l.cost == null ? null : Text(Fmt.money(l.cost!)),
                    ),
                ]),
        ]),
      ),
    );
  }

  Widget _itemTile(MaintItem i, DateTime now) {
    final st = i.status(now, c.km);
    final scheme = Theme.of(context).colorScheme;
    final color = switch (st) {
      Status.overdue => scheme.error,
      Status.soon => Colors.orange.shade800,
      Status.ok => Colors.green.shade700,
      Status.unknown => scheme.outline,
    };
    final parts = <String>[];
    final d = i.daysLeft(now);
    if (d != null) {
      parts.add(d < 0 ? 'متأخر ${-d} يوم' : (d == 0 ? 'اليوم' : 'بعد $d يوم (${Fmt.date(i.dueDate!)})'));
    }
    final k = i.kmLeft(c.km);
    if (k != null) parts.add(k < 0 ? 'تجاوز ${Fmt.integer(-k)} كم' : 'باقي ${Fmt.integer(k)} كم');
    if (parts.isEmpty) parts.add('حدّد الموعد');
    return Card(
      child: ListTile(
        leading: Icon(kindInfo[i.kind]!.icon, color: color),
        title: Text(i.title),
        subtitle: Text(parts.join(' · '), style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_left),
        onTap: () => _openItem(i),
      ),
    );
  }
}
