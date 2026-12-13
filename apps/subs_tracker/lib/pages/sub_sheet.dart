import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../models.dart';

Future<Subscription?> showSubSheet(BuildContext context,
    {required String currency, Subscription? existing}) {
  return showModalBottomSheet<Subscription>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SubSheet(currency: currency, existing: existing),
  );
}

class _SubSheet extends StatefulWidget {
  const _SubSheet({required this.currency, this.existing});
  final String currency;
  final Subscription? existing;

  @override
  State<_SubSheet> createState() => _SubSheetState();
}

class _SubSheetState extends State<_SubSheet> {
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _amount = TextEditingController(
      text: widget.existing == null ? '' : Fmt.number(widget.existing!.amount));
  late Cycle _cycle = widget.existing?.cycle ?? Cycle.monthly;
  late DateTime _start = widget.existing?.startDate ?? DateTime.now();
  late int _remind = widget.existing?.remindDaysBefore ?? 2;
  String? _nameError;
  String? _amountError;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final v = Fmt.parse(_amount.text);
    setState(() {
      _nameError = name.isEmpty ? 'اكتب اسم الاشتراك' : null;
      _amountError = (v == null || v <= 0) ? 'اكتب مبلغًا صحيحًا' : null;
    });
    if (_nameError != null || _amountError != null) return;
    final e = widget.existing;
    Navigator.pop(
      context,
      Subscription(
        id: e?.id ?? newId(),
        name: name,
        amount: v!,
        cycle: _cycle,
        startDate: DateTime(_start.year, _start.month, _start.day),
        remindDaysBefore: _remind,
        note: e?.note ?? '',
        paused: e?.paused ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(context).bottom + 16),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.existing == null ? 'اشتراك جديد' : 'تعديل الاشتراك',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (widget.existing == null)
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final p in servicePresets)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ActionChip(
                        label: Text(p),
                        onPressed: () => setState(() => _name.text = p),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: 'الاسم', errorText: _nameError),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'المبلغ',
              suffixText: widget.currency,
              errorText: _amountError,
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<Cycle>(
            showSelectedIcon: false,
            segments: [
              for (final c in Cycle.values) ButtonSegment(value: c, label: Text(cycleLabels[c]!)),
            ],
            selected: {_cycle},
            onSelectionChanged: (s) => setState(() => _cycle = s.first),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month),
            label: Text('تاريخ الخصم: ${Fmt.date(_start)}'),
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _start,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (d != null) setState(() => _start = d);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _remind,
            decoration: const InputDecoration(labelText: 'ذكّرني قبل التجديد'),
            items: const [
              DropdownMenuItem(value: -1, child: Text('بدون تذكير')),
              DropdownMenuItem(value: 0, child: Text('يوم التجديد')),
              DropdownMenuItem(value: 1, child: Text('قبل يوم')),
              DropdownMenuItem(value: 2, child: Text('قبل يومين')),
              DropdownMenuItem(value: 3, child: Text('قبل 3 أيام')),
              DropdownMenuItem(value: 7, child: Text('قبل أسبوع')),
            ],
            onChanged: (v) => setState(() => _remind = v ?? 2),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('حفظ')),
        ]),
      ),
    );
  }
}
