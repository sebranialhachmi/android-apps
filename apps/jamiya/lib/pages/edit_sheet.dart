import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../models.dart';

Future<Jamiya?> showJamiyaSheet(BuildContext context, {Jamiya? initial}) => showModalBottomSheet<Jamiya>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _JamiyaSheet(initial: initial),
    );

class _JamiyaSheet extends StatefulWidget {
  const _JamiyaSheet({this.initial});
  final Jamiya? initial;

  @override
  State<_JamiyaSheet> createState() => _JamiyaSheetState();
}

class _JamiyaSheetState extends State<_JamiyaSheet> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _amount =
      TextEditingController(text: widget.initial == null ? '' : Fmt.number(widget.initial!.amount));
  late final _memberInput = TextEditingController();
  late final List<String> _members = [...?widget.initial?.members];
  late DateTime _start = widget.initial == null
      ? DateTime(DateTime.now().year, DateTime.now().month)
      : DateTime(widget.initial!.startYear, widget.initial!.startMonth);
  late int _day = widget.initial?.payDay ?? 1;
  late String _currency = widget.initial?.currency ?? currencies.first;
  late bool _remind = widget.initial?.remind ?? true;

  void _addMembers() {
    final names = _memberInput.text.split(RegExp(r'[\n,،]')).map((s) => s.trim()).where((s) => s.isNotEmpty);
    setState(() {
      _members.addAll(names);
      _memberInput.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(editing ? 'تعديل الجمعية' : 'جمعية جديدة', style: Theme.of(context).textTheme.titleLarge),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'الاسم', hintText: 'جمعية العائلة')),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'القسط الشهري لكل عضو'),
              ),
            ),
            const SizedBox(width: 8),
            DropdownButton<String>(
              value: _currency,
              items: [for (final c in currencies) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _currency = v ?? _currency),
            ),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text('أول شهر: ${_start.month}/${_start.year}'),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _start,
                    firstDate: DateTime(2015),
                    lastDate: DateTime(2040),
                    helpText: 'اختر أي يوم في أول شهر',
                  );
                  if (d != null) setState(() => _start = DateTime(d.year, d.month));
                },
              ),
            ),
            const SizedBox(width: 8),
            const Text('يوم الاستلام'),
            const SizedBox(width: 10),
            DropdownButton<int>(
              value: _day,
              items: [for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text('$d'))],
              onChanged: (v) => setState(() => _day = v ?? 1),
            ),
          ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('ذكّرني يوم الاستلام'),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
          const Divider(),
          Text('الأعضاء بترتيب الاستلام (${_members.length})', style: Theme.of(context).textTheme.titleMedium),
          if (editing)
            const Text('تغيير الترتيب بعد البدء قد يخلط سجل الدفعات.', style: TextStyle(fontSize: 12)),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _memberInput,
                decoration: const InputDecoration(hintText: 'اسم، أو عدة أسماء مفصولة بفاصلة'),
                onSubmitted: (_) => _addMembers(),
              ),
            ),
            IconButton(tooltip: 'إضافة', icon: const Icon(Icons.person_add_alt), onPressed: _addMembers),
          ]),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: true,
            onReorder: (a, b) => setState(() {
              if (b > a) b--;
              _members.insert(b, _members.removeAt(a));
            }),
            children: [
              for (var i = 0; i < _members.length; i++)
                ListTile(
                  key: ValueKey('m$i${_members[i]}'),
                  dense: true,
                  leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
                  title: Text(_members[i]),
                  trailing: editing
                      ? null
                      : IconButton(
                          tooltip: 'حذف',
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _members.removeAt(i)),
                        ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              final a = Fmt.parse(_amount.text);
              if (a == null || a <= 0) return showSnack(context, 'اكتب القسط الشهري');
              if (_members.length < 2) return showSnack(context, 'أضف عضوين على الأقل');
              final old = widget.initial;
              Navigator.pop(
                context,
                Jamiya(
                  id: old?.id,
                  name: _name.text.trim().isEmpty ? 'جمعية' : _name.text.trim(),
                  amount: a,
                  members: _members,
                  startYear: _start.year,
                  startMonth: _start.month,
                  payDay: _day,
                  currency: _currency,
                  remind: _remind,
                  paid: old?.paid,
                  received: old?.received,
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
