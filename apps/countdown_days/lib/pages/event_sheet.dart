import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../events.dart';

const hijriMonths = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
  'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

Future<CountdownEvent?> showEventSheet(BuildContext context, CountdownEvent? existing) {
  return showModalBottomSheet<CountdownEvent>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EventSheet(existing: existing),
  );
}

class _EventSheet extends StatefulWidget {
  const _EventSheet({this.existing});
  final CountdownEvent? existing;

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> {
  late final TextEditingController _title;
  late Repeat _repeat;
  late DateTime _date;
  late int _hMonth;
  late int _hDay;
  late int _dom;
  late int _icon;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _repeat = e?.repeat ?? Repeat.once;
    final now = DateTime.now();
    _date = e?.date ?? DateTime(now.year, now.month, now.day).add(const Duration(days: 30));
    _hMonth = e?.hMonth ?? 9;
    _hDay = e?.hDay ?? 1;
    _dom = e?.dayOfMonth ?? 27;
    _icon = e?.icon ?? 0;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 30),
    );
    if (d != null) setState(() => _date = d);
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      showSnack(context, 'اكتب اسم المناسبة');
      return;
    }
    final e = widget.existing;
    Navigator.pop(
      context,
      CountdownEvent(
        id: e?.id ?? newId(),
        title: title,
        repeat: _repeat,
        date: _date,
        hMonth: _hMonth,
        hDay: _hDay,
        dayOfMonth: _dom,
        icon: _icon,
        builtIn: e?.builtIn ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.existing == null ? 'مناسبة جديدة' : 'تعديل المناسبة',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            autofocus: widget.existing == null,
            decoration: const InputDecoration(labelText: 'الاسم', hintText: 'السفر، الزواج، الإجازة…'),
          ),
          const SizedBox(height: 12),
          GlideSegmentedButton<Repeat>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Repeat.once, label: Text('مرة')),
              ButtonSegment(value: Repeat.yearly, label: Text('سنوي')),
              ButtonSegment(value: Repeat.hijriYearly, label: Text('هجري')),
              ButtonSegment(value: Repeat.monthly, label: Text('شهري')),
            ],
            selected: {_repeat},
            onSelectionChanged: (s) => setState(() => _repeat = s.first),
          ),
          const SizedBox(height: 12),
          if (_repeat == Repeat.once || _repeat == Repeat.yearly)
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month),
              label: Text(Fmt.date(_date)),
            ),
          if (_repeat == Repeat.hijriYearly)
            Row(children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _hDay,
                  decoration: const InputDecoration(labelText: 'اليوم'),
                  items: [for (var d = 1; d <= 30; d++) DropdownMenuItem(value: d, child: Text('$d'))],
                  onChanged: (v) => setState(() => _hDay = v ?? 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  initialValue: _hMonth,
                  decoration: const InputDecoration(labelText: 'الشهر الهجري'),
                  items: [
                    for (var m = 1; m <= 12; m++)
                      DropdownMenuItem(value: m, child: Text(hijriMonths[m - 1])),
                  ],
                  onChanged: (v) => setState(() => _hMonth = v ?? 1),
                ),
              ),
            ]),
          if (_repeat == Repeat.monthly)
            DropdownButtonFormField<int>(
              initialValue: _dom,
              decoration: const InputDecoration(labelText: 'اليوم من كل شهر'),
              items: [for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text('$d'))],
              onChanged: (v) => setState(() => _dom = v ?? 27),
            ),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (var i = 0; i < eventIcons.length; i++)
              ChoiceChip(
                label: Icon(eventIcons[i], size: 20),
                selected: _icon == i,
                onSelected: (_) => setState(() => _icon = i),
              ),
          ]),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('حفظ')),
        ]),
      ),
    );
  }
}
