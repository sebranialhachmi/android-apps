import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import 'ui.dart';

/// إضافة أو تعديل مصروف/دخل.
Future<void> showTxnSheet(BuildContext context, AppData d, {TxnType type = TxnType.expense, Txn? edit, String? potId}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _TxnSheet(data: d, type: edit?.type ?? type, edit: edit, potId: edit?.potId ?? potId),
  );
}

class _TxnSheet extends StatefulWidget {
  const _TxnSheet({required this.data, required this.type, this.edit, this.potId});
  final AppData data;
  final TxnType type;
  final Txn? edit;
  final String? potId;

  @override
  State<_TxnSheet> createState() => _TxnSheetState();
}

class _TxnSheetState extends State<_TxnSheet> {
  late TxnType _type = widget.type;
  late final _amount = TextEditingController(text: widget.edit == null ? '' : Fmt.number(widget.edit!.amount));
  late final _note = TextEditingController(text: widget.edit?.note ?? '');
  late String? _cat = widget.edit?.categoryId;
  late DateTime _date = widget.edit?.date ?? DateTime.now();
  late String? _pot = widget.potId;

  AppData get d => widget.data;

  Future<void> _save() async {
    final amount = Fmt.parse(_amount.text) ?? 0;
    if (amount <= 0) {
      showSnack(context, tr('اكتب المبلغ', 'Enter the amount'));
      return;
    }
    final cats = d.categoriesOf(_type);
    final cat = cats.any((c) => c.id == _cat) ? _cat! : (cats.isEmpty ? 'other' : cats.last.id);
    final pot = _type == TxnType.expense ? _pot : null;
    final e = widget.edit;
    if (e == null) {
      await d.addTxn(Txn(type: _type, amount: amount, categoryId: cat, note: _note.text.trim(), date: _date, potId: pot));
    } else {
      e
        ..type = _type
        ..amount = amount
        ..categoryId = cat
        ..note = _note.text.trim()
        ..date = _date
        ..potId = pot;
      await d.save();
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cats = d.categoriesOf(_type);
    final color = _type == TxnType.expense ? expenseColor : incomeColor;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlideSegmentedButton<TxnType>(
              segments: [
                ButtonSegment(
                  value: TxnType.expense,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  label: Text(tr('مصروف', 'Expense')),
                ),
                ButtonSegment(value: TxnType.income, icon: const Icon(Icons.add_circle_outline_rounded), label: Text(tr('دخل', 'Income'))),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _cat = null;
              }),
            ),
            const SizedBox(height: 14),
            AmountField(controller: _amount, autofocus: widget.edit == null, color: color),
            const SizedBox(height: 14),
            Text(tr('الفئة', 'Category'), style: t.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in cats)
                  ChoiceChip(
                    avatar: Icon(c.iconData, size: 18, color: _cat == c.id ? Colors.white : c.colorValue),
                    label: Text(c.name),
                    selected: _cat == c.id,
                    selectedColor: c.colorValue,
                    labelStyle: TextStyle(color: _cat == c.id ? Colors.white : Brand.ink, fontWeight: FontWeight.w600),
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _cat = c.id),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _note,
              decoration: InputDecoration(
                labelText: tr('ملاحظة (مثال: هاتف جديد)', 'Note (e.g. new phone)'),
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: Text(dayLabel(_date, DateTime.now())),
                    onPressed: () async {
                      final p = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2015),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (p != null) setState(() => _date = DateTime(p.year, p.month, p.day, _date.hour, _date.minute));
                    },
                  ),
                ),
                if (_type == TxnType.expense && d.pots.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      initialValue: _pot,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: tr('ادفع من', 'Pay from'),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      items: [
                        DropdownMenuItem(value: null, child: Text(tr('رصيدي', 'My balance'))),
                        for (final p in d.pots)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name, overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (v) => setState(() => _pot = v),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                if (widget.edit != null) ...[
                  IconButton.outlined(
                    tooltip: tr('حذف', 'Delete'),
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: tr('حذف هذا التسجيل؟', 'Delete this entry?'),
                        destructive: true,
                        confirmText: tr('حذف', 'Delete'),
                      );
                      if (!ok) return;
                      await d.removeTxn(widget.edit!);
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: color),
                    onPressed: _save,
                    child: Text(tr('حفظ', 'Save')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
