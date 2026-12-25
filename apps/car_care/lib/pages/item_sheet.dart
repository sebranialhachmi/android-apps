import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../models.dart';

sealed class ItemResult {}

class ItemSaved extends ItemResult {
  ItemSaved(this.item);
  final MaintItem item;
}

class ItemDone extends ItemResult {
  ItemDone(this.item, this.km, this.cost);
  final MaintItem item;
  final int km;
  final double? cost;
}

class ItemDeleted extends ItemResult {
  ItemDeleted(this.item);
  final MaintItem item;
}

Future<ItemResult?> showItemSheet(BuildContext context, {required Car car, MaintItem? item}) =>
    showModalBottomSheet<ItemResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ItemSheet(car: car, item: item),
    );

class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.car, this.item});
  final Car car;
  final MaintItem? item;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  late ItemKind _kind = widget.item?.kind ?? ItemKind.oil;
  late final _title = TextEditingController(text: widget.item?.title ?? kindInfo[_kind]!.title);
  late DateTime? _date = widget.item?.dueDate;
  late final _dueKm = TextEditingController(text: widget.item?.dueKm?.toString() ?? '');
  late final _everyMonths =
      TextEditingController(text: (widget.item?.everyMonths ?? kindInfo[_kind]!.months)?.toString() ?? '');
  late final _everyKm =
      TextEditingController(text: (widget.item?.everyKm ?? kindInfo[_kind]!.km)?.toString() ?? '');
  late int _remind = widget.item?.remindDays ?? 7;

  void _pickKind(ItemKind k) => setState(() {
        _kind = k;
        _title.text = kindInfo[k]!.title;
        _everyMonths.text = kindInfo[k]!.months?.toString() ?? '';
        _everyKm.text = kindInfo[k]!.km?.toString() ?? '';
      });

  int? _int(TextEditingController c) => Fmt.parse(c.text)?.round();

  MaintItem _apply(MaintItem i) => i
    ..kind = _kind
    ..title = _title.text.trim().isEmpty ? kindInfo[_kind]!.title : _title.text.trim()
    ..dueDate = _date
    ..dueKm = _int(_dueKm)
    ..everyMonths = _int(_everyMonths)
    ..everyKm = _int(_everyKm)
    ..remindDays = _remind;

  Future<void> _done() async {
    final km = TextEditingController(text: '${widget.car.km}');
    final cost = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('تم: ${_title.text}'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: km,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'العداد الآن', suffixText: 'كم'),
          ),
          TextField(
            controller: cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'التكلفة (اختياري)'),
          ),
          if (kindInfo[_kind]!.expiry)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('بعد الحفظ حدّث تاريخ الانتهاء الجديد.', style: TextStyle(fontSize: 12)),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final item = _apply(widget.item!);
    Navigator.pop(context, ItemDone(item, _int(km) ?? widget.car.km, Fmt.parse(cost.text)));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.item != null;
    final expiry = kindInfo[_kind]!.expiry;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(editing ? _title.text : 'بند جديد', style: Theme.of(context).textTheme.titleLarge),
          if (!editing)
            Wrap(spacing: 6, children: [
              for (final k in ItemKind.values)
                ChoiceChip(label: Text(kindInfo[k]!.title), selected: _kind == k, onSelected: (_) => _pickKind(k)),
            ]),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'الاسم')),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(_date == null
                ? (expiry ? 'تاريخ الانتهاء' : 'الموعد القادم (اختياري)')
                : '${expiry ? 'ينتهي' : 'الموعد'}: ${Fmt.date(_date!)}'),
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date ?? DateTime.now(),
                firstDate: DateTime(2015),
                lastDate: DateTime(2045),
              );
              if (d != null) setState(() => _date = d);
            },
          ),
          if (!expiry) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _dueKm,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'عند العداد (اختياري)', suffixText: 'كم'),
            ),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _everyMonths,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'يتكرر كل', suffixText: 'شهر'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _everyKm,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'أو كل', suffixText: 'كم'),
                ),
              ),
            ]),
          ],
          Row(children: [
            const Expanded(child: Text('ذكّرني قبل الموعد بـ')),
            DropdownButton<int>(
              value: _remind,
              items: [for (final d in [1, 3, 7, 14, 30]) DropdownMenuItem(value: d, child: Text('$d يوم'))],
              onChanged: (v) => setState(() => _remind = v ?? 7),
            ),
          ]),
          const SizedBox(height: 12),
          if (editing && !expiry)
            FilledButton.icon(onPressed: _done, icon: const Icon(Icons.check), label: const Text('تم الآن')),
          if (editing && expiry)
            FilledButton.icon(onPressed: _done, icon: const Icon(Icons.check), label: const Text('جدّدته')),
          const SizedBox(height: 8),
          Row(children: [
            if (editing)
              TextButton.icon(
                onPressed: () => Navigator.pop(context, ItemDeleted(widget.item!)),
                icon: const Icon(Icons.delete_outline),
                label: const Text('حذف'),
              ),
            const Spacer(),
            FilledButton.tonal(
              onPressed: () {
                final item = _apply(widget.item ?? MaintItem(kind: _kind));
                Navigator.pop(context, ItemSaved(item));
                if (item.dueDate != null) Reminders.instance.requestPermission();
              },
              child: const Text('حفظ'),
            ),
          ]),
        ]),
      ),
    );
  }
}
