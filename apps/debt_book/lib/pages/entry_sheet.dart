import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../models.dart';

/// نافذة إضافة أو تعديل حركة. ترجع الحركة أو null.
Future<Entry?> showEntrySheet(
  BuildContext context, {
  required String personId,
  required EntryKind kind,
  required String currency,
  Entry? existing,
}) {
  return showModalBottomSheet<Entry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EntrySheet(
        personId: personId, kind: kind, currency: currency, existing: existing),
  );
}

class _EntrySheet extends StatefulWidget {
  const _EntrySheet({
    required this.personId,
    required this.kind,
    required this.currency,
    this.existing,
  });
  final String personId;
  final EntryKind kind;
  final String currency;
  final Entry? existing;

  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  late final _amount = TextEditingController(
      text: widget.existing == null ? '' : Fmt.number(widget.existing!.amount));
  late final _note = TextEditingController(text: widget.existing?.note);
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late DateTime? _due = widget.existing?.dueDate;
  late EntryKind _kind = widget.kind;
  String? _error;

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );

  void _save() {
    final v = Fmt.parse(_amount.text);
    if (v == null || v <= 0) {
      setState(() => _error = 'اكتب مبلغًا صحيحًا');
      return;
    }
    final e = widget.existing;
    if (e != null) {
      e
        ..kind = _kind
        ..amount = v
        ..note = _note.text.trim()
        ..date = _date
        ..dueDate = _due;
      Navigator.pop(context, e);
    } else {
      Navigator.pop(
        context,
        Entry(
          id: newId(),
          personId: widget.personId,
          kind: _kind,
          amount: v,
          note: _note.text.trim(),
          date: _date,
          dueDate: _due,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<EntryKind>(
            segments: const [
              ButtonSegment(value: EntryKind.gave, label: Text('أعطيت (دَين)')),
              ButtonSegment(value: EntryKind.got, label: Text('أخذت (سداد)')),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(context).textTheme.headlineSmall,
            decoration: InputDecoration(
              labelText: 'المبلغ',
              suffixText: widget.currency,
              errorText: _error,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)', hintText: 'مثال: خبز وحليب'),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event),
            title: const Text('التاريخ'),
            trailing: Text(Fmt.date(_date)),
            onTap: () async {
              final d = await _pick(_date);
              if (d != null) setState(() => _date = d);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.alarm),
            title: const Text('موعد السداد وتذكير'),
            subtitle: const Text('يصلك تذكير الساعة 10 صباحًا في ذلك اليوم'),
            trailing: _due == null
                ? const Text('بدون')
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(Fmt.date(_due!)),
                      IconButton(
                        onPressed: () => setState(() => _due = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
            onTap: () async {
              final d = await _pick(_due ?? DateTime.now().add(const Duration(days: 7)));
              if (d != null) setState(() => _due = d);
            },
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}
