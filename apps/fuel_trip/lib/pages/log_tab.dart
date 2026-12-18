import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../fuel.dart';

class LogTab extends StatefulWidget {
  const LogTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<LogTab> createState() => _LogTabState();
}

class _LogTabState extends State<LogTab> with AutomaticKeepAliveClientMixin {
  late final List<FillUp> _fills = widget.store.readList('fills').map(FillUp.fromJson).toList()
    ..sort((a, b) => b.at.compareTo(a.at));

  @override
  bool get wantKeepAlive => true;

  Future<void> _save() => widget.store.writeList('fills', _fills.map((e) => e.toJson()).toList());

  Future<void> _add() async {
    final odo = TextEditingController(text: _fills.isEmpty ? '' : Fmt.integer(_fills.map((f) => f.odometer).reduce((a, b) => a > b ? a : b)).replaceAll(',', ''));
    final liters = TextEditingController();
    final total = TextEditingController();
    var full = true;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(c).bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('تعبئة جديدة', style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(
              controller: odo,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'قراءة العدّاد', suffixText: 'كم'),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: liters,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'اللترات'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: total,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'المبلغ', suffixText: 'ر.س'),
                ),
              ),
            ]),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: full,
              onChanged: (v) => set(() => full = v),
              title: const Text('فُلّ (تعبئة كاملة)'),
              subtitle: const Text('الاستهلاك يُحسب بين تعبئتين كاملتين'),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
          ]),
        ),
      ),
    );
    final o = Fmt.parse(odo.text) ?? 0;
    final l = Fmt.parse(liters.text) ?? 0;
    final c = Fmt.parse(total.text) ?? 0;
    if (ok != true || o <= 0 || l <= 0) return;
    setState(() => _fills.insert(0, FillUp(id: newId(), at: DateTime.now(), odometer: o, liters: l, total: c, full: full)));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = Theme.of(context).textTheme;
    final cons = realConsumption(_fills);
    final now = DateTime.now();
    return Stack(children: [
      ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        Row(children: [
          Expanded(
            child: StatTile(
              icon: Icons.speed_rounded,
              label: 'استهلاكك الفعلي',
              value: cons == null ? '—' : '${cons.kmPerL.toStringAsFixed(1)} كم/لتر',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              icon: Icons.calendar_month_rounded,
              label: 'مصروف هذا الشهر',
              value: Fmt.money(monthSpend(_fills, now.year, now.month)),
            ),
          ),
        ]),
        if (cons != null) ...[
          const SizedBox(height: 10),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                InfoRow('لتر لكل 100 كم', cons.l100.toStringAsFixed(1)),
                InfoRow('تكلفة الكيلومتر', '${(cons.costPerKm * 100).toStringAsFixed(1)} هللة'),
                InfoRow('المسافة المحسوبة', '${Fmt.integer(cons.km)} كم'),
              ]),
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_fills.isEmpty)
          const EmptyState(
            icon: Icons.local_gas_station_rounded,
            title: 'سجّل أول تعبئة',
            subtitle: 'اكتب قراءة العداد واللترات والمبلغ عند كل تعبئة، ويحسب لك استهلاك سيارتك.',
          )
        else ...[
          const SectionTitle('التعبئات'),
          const SizedBox(height: 8),
          for (final f in _fills)
            Card(
              child: ListTile(
                leading: IconBadge(f.full ? Icons.local_gas_station_rounded : Icons.water_drop_outlined, size: 40),
                title: Text('${Fmt.number(f.liters)} لتر · ${Fmt.money(f.total)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${Fmt.date(f.at)} · العداد ${Fmt.integer(f.odometer)}${f.full ? '' : ' · جزئية'}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () async {
                    if (await confirmDialog(context, title: 'حذف التعبئة؟', destructive: true, confirmText: 'حذف')) {
                      setState(() => _fills.remove(f));
                      await _save();
                    }
                  },
                ),
              ),
            ),
        ],
        Text('', style: t.bodySmall),
      ]),
      PositionedDirectional(
        bottom: 16,
        end: 16,
        child: FloatingActionButton.extended(
          heroTag: 'fill',
          onPressed: _add,
          icon: const Icon(Icons.add_rounded),
          label: const Text('تعبئة'),
        ),
      ),
    ]);
  }
}
