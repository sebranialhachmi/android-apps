import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../models.dart';

Future<Expense?> showExpenseSheet(BuildContext context, {required Group group, Expense? initial}) =>
    showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ExpenseSheet(group: group, initial: initial),
    );

class _ExpenseSheet extends StatefulWidget {
  const _ExpenseSheet({required this.group, this.initial});
  final Group group;
  final Expense? initial;

  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _amount =
      TextEditingController(text: widget.initial == null ? '' : Fmt.number(widget.initial!.amount));
  late int _payer = widget.initial?.payer ?? 0;
  late final Set<int> _among =
      widget.initial?.among.toSet() ?? {for (var i = 0; i < widget.group.members.length; i++) i};

  @override
  Widget build(BuildContext context) {
    final m = widget.group.members;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.initial == null ? 'مصروف جديد' : 'تعديل المصروف', style: Theme.of(context).textTheme.titleLarge),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'على ماذا؟', hintText: 'عشاء، بنزين، إيجار')),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'المبلغ', suffixText: widget.group.currency),
          ),
          const SizedBox(height: 12),
          const Text('من دفع؟'),
          Wrap(spacing: 6, children: [
            for (var i = 0; i < m.length; i++)
              ChoiceChip(label: Text(m[i]), selected: _payer == i, onSelected: (_) => setState(() => _payer = i)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            const Expanded(child: Text('بين من يُقسم؟')),
            TextButton(
              onPressed: () => setState(() => _among.length == m.length
                  ? _among.clear()
                  : _among.addAll([for (var i = 0; i < m.length; i++) i])),
              child: Text(_among.length == m.length ? 'إلغاء الكل' : 'الكل'),
            ),
          ]),
          Wrap(spacing: 6, children: [
            for (var i = 0; i < m.length; i++)
              FilterChip(
                label: Text(m[i]),
                selected: _among.contains(i),
                onSelected: (v) => setState(() => v ? _among.add(i) : _among.remove(i)),
              ),
          ]),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              final a = Fmt.parse(_amount.text);
              if (a == null || a <= 0) return showSnack(context, 'اكتب المبلغ');
              if (_among.isEmpty) return showSnack(context, 'اختر شخصًا واحدًا على الأقل');
              Navigator.pop(
                context,
                Expense(
                  id: widget.initial?.id,
                  title: _title.text.trim(),
                  amount: a,
                  payer: _payer,
                  among: _among.toList()..sort(),
                  date: widget.initial?.date,
                ),
              );
            },
            child: const Text('حفظ'),
          ),
        ]),
      ),
    );
  }
}
