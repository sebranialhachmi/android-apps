import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../tariff.dart';

class AppliancesPage extends StatefulWidget {
  const AppliancesPage({super.key, required this.store, required this.category, required this.fee});
  final LocalStore store;
  final Category category;
  final double fee;

  @override
  State<AppliancesPage> createState() => _AppliancesPageState();
}

class _AppliancesPageState extends State<AppliancesPage> {
  late final List<Appliance> _items =
      widget.store.readList('appliances').map(Appliance.fromJson).toList();

  Future<void> _save() => widget.store.writeList('appliances', _items.map((e) => e.toJson()).toList());

  Future<void> _edit([Appliance? a]) async {
    final result = await showModalBottomSheet<Appliance>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ApplianceSheet(initial: a),
    );
    if (result == null) return;
    setState(() {
      if (a == null) {
        _items.add(result);
      } else {
        final i = _items.indexOf(a);
        _items[i] = result;
      }
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final kwh = _items.fold<double>(0, (s, a) => s + a.monthlyKwh);
    final bill = calcBill(kwh, widget.category, widget.fee);
    final t = Theme.of(context).textTheme;
    return AdScaffold(
      appBar: AppBar(title: const Text('استهلاك أجهزتي')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('جهاز'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        HeroCard(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('تقدير شهري', style: t.titleSmall?.copyWith(color: Colors.white70)),
                const SizedBox(height: 4),
                Text(Fmt.money(bill.total),
                    style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                Text('${Fmt.integer(kwh)} كيلوواط ساعة في 30 يومًا',
                    style: t.bodyMedium?.copyWith(color: Colors.white70)),
              ]),
            ),
            const Icon(Icons.electric_meter_rounded, size: 48),
          ]),
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          const EmptyState(
            icon: Icons.ac_unit_rounded,
            title: 'أضف أجهزة بيتك',
            subtitle: 'اختر من الأجهزة الشائعة أو اكتب قدرة جهازك بالواط وساعات تشغيله يوميًا.',
          )
        else ...[
          const SectionTitle('الأجهزة'),
          const SizedBox(height: 8),
          for (final a in _items)
            Card(
              child: ListTile(
                leading: const IconBadge(Icons.power_rounded),
                title: Text(a.count > 1 ? '${a.name} × ${a.count}' : a.name),
                subtitle: Text('${Fmt.integer(a.watts)} واط · ${Fmt.number(a.hours)} ساعة يوميًا'),
                trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${Fmt.integer(a.monthlyKwh)} ك.و.س', style: const TextStyle(fontWeight: FontWeight.w800)),
                  if (kwh > 0)
                    Text('${Fmt.integer(a.monthlyKwh / kwh * 100)}%', style: t.bodySmall?.copyWith(color: Brand.inkSoft)),
                ]),
                onTap: () => _edit(a),
                onLongPress: () async {
                  if (await confirmDialog(context, title: 'حذف ${a.name}؟', destructive: true, confirmText: 'حذف')) {
                    setState(() => _items.remove(a));
                    await _save();
                  }
                },
              ),
            ),
          const SizedBox(height: 6),
          Text('اضغط مطولًا على جهاز لحذفه.', style: t.bodySmall?.copyWith(color: Brand.inkSoft), textAlign: TextAlign.center),
        ],
      ]),
    );
  }
}

class _ApplianceSheet extends StatefulWidget {
  const _ApplianceSheet({this.initial});
  final Appliance? initial;

  @override
  State<_ApplianceSheet> createState() => _ApplianceSheetState();
}

class _ApplianceSheetState extends State<_ApplianceSheet> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _watts = TextEditingController(text: widget.initial == null ? '' : Fmt.number(widget.initial!.watts));
  late final _hours = TextEditingController(text: widget.initial == null ? '' : Fmt.number(widget.initial!.hours));
  late int _count = widget.initial?.count ?? 1;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (widget.initial == null) ...[
            const SectionTitle('أجهزة شائعة'),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in presets)
                ActionChip(
                  label: Text(p.$1),
                  onPressed: () => setState(() {
                    _name.text = p.$1;
                    _watts.text = Fmt.number(p.$2);
                    _hours.text = Fmt.number(p.$3);
                  }),
                ),
            ]),
            const SizedBox(height: 14),
          ],
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم الجهاز')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _watts,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'القدرة', suffixText: 'واط'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _hours,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'ساعات يوميًا'),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Text('العدد'),
            const Spacer(),
            IconButton.filledTonal(
              onPressed: _count > 1 ? () => setState(() => _count--) : null,
              icon: const Icon(Icons.remove_rounded),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text('$_count', style: Theme.of(context).textTheme.titleLarge),
            ),
            IconButton.filledTonal(onPressed: () => setState(() => _count++), icon: const Icon(Icons.add_rounded)),
          ]),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final w = Fmt.parse(_watts.text) ?? 0;
              final h = Fmt.parse(_hours.text) ?? 0;
              if (_name.text.trim().isEmpty || w <= 0 || h <= 0) {
                showSnack(context, 'اكتب اسم الجهاز وقدرته وساعات تشغيله');
                return;
              }
              Navigator.pop(
                context,
                Appliance(name: _name.text.trim(), watts: w, hours: h > 24 ? 24 : h, count: _count),
              );
            },
            child: const Text('حفظ'),
          ),
        ]),
      ),
    );
  }
}
