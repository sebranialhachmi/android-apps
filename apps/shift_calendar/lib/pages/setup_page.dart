import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../shifts.dart';
import '../store.dart';

/// إعداد نمط الدوام: نمط جاهز أو مخصص، وتاريخ البداية، وأوقات الورديات والتذكير.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.store, this.first = false, this.onDone});
  final ShiftStore store;
  final bool first;
  final VoidCallback? onDone;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  Schedule get s => widget.store.schedule;
  late List<ShiftType> _cycle = s.cycle;
  late final _name = TextEditingController(text: s.name);

  Future<void> _save() async {
    s.setPattern(_cycle.isEmpty ? [ShiftType.off] : _cycle);
    s.name = _name.text.trim();
    if (s.remind) await Reminders.instance.requestPermission().catchError((_) => false);
    await widget.store.save();
    if (!mounted) return;
    if (widget.first) {
      widget.onDone?.call();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickTime(ShiftType t) async {
    final m = s.startMinutes[t.name == 'day' ? 'D' : t.name == 'evening' ? 'E' : 'N'] ?? 420;
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60));
    if (picked != null) setState(() => s.setTime(t, picked.hour * 60 + picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final used = ShiftType.values.where((x) => x.isWork && _cycle.contains(x));
    return Scaffold(
      appBar: GradientAppBarFrame(child: AppBar(title: Text(widget.first ? 'نمط دوامك' : 'تعديل نمط الدوام'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          SectionTitle('اختر نمطًا جاهزًا'),
          const SizedBox(height: 8),
          for (final (name, p) in presets)
            Card(
              child: ListTile(
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Wrap(spacing: 3, children: [for (final ch in p.split('')) _Dot(_fromCode(ch))]),
                trailing: Icon(_code(_cycle) == p ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: Brand.green),
                onTap: () => setState(() => _cycle = [for (final ch in p.split('')) _fromCode(ch)]),
              ),
            ),
          const SizedBox(height: 16),
          SectionTitle('أو كوّن نمطك يومًا بيوم'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_cycle.isEmpty) Text('أضف أيام الدورة بالترتيب.', style: t.bodyMedium),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < _cycle.length; i++)
                        InputChip(
                          avatar: Icon(_cycle[i].icon, size: 16, color: _cycle[i].color),
                          label: Text('${i + 1}. ${_cycle[i].label}'),
                          onDeleted: () => setState(() => _cycle = [..._cycle]..removeAt(i)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final x in ShiftType.values)
                        ActionChip(
                          avatar: Icon(Icons.add_rounded, size: 16, color: x.color),
                          label: Text(x.label),
                          onPressed: _cycle.length >= 42 ? null : () => setState(() => _cycle = [..._cycle, x]),
                        ),
                    ],
                  ),
                  Text('الدورة ${_cycle.length} يومًا وتتكرر.', style: t.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionTitle('متى بدأت هذه الدورة؟'),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_rounded),
              title: Text('اليوم الأول: ${Fmt.date(s.start)}'),
              subtitle: Text(_cycle.isEmpty ? '' : 'يكون فيه: ${_cycle.first.label}'),
              trailing: const Icon(Icons.edit_calendar_rounded),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: s.start,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                  helpText: 'اختر يومًا يوافق أول يوم في الدورة',
                );
                if (d != null) setState(() => s.start = dateOnly(d));
              },
            ),
          ),
          if (used.isNotEmpty) ...[
            const SizedBox(height: 16),
            SectionTitle('بداية كل وردية'),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final x in used)
                    ListTile(
                      leading: Icon(x.icon, color: x.color),
                      title: Text('الدوام ال${x.label}'),
                      trailing: Text(s.timeOf(x), style: const TextStyle(fontWeight: FontWeight.w800)),
                      onTap: () => _pickTime(x),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: s.remind,
                  onChanged: (v) => setState(() => s.remind = v),
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: const Text('ذكّرني قبل الدوام'),
                ),
                if (s.remind)
                  ListTile(
                    title: const Text('قبل الدوام بـ'),
                    trailing: DropdownButton<int>(
                      value: s.remindMinutes,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 30, child: Text('30 دقيقة')),
                        DropdownMenuItem(value: 60, child: Text('ساعة')),
                        DropdownMenuItem(value: 120, child: Text('ساعتين')),
                        DropdownMenuItem(value: 720, child: Text('12 ساعة')),
                      ],
                      onChanged: (v) => setState(() => s.remindMinutes = v ?? 60),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم التقويم (اختياري)، مثل: دوام المستشفى')),
          const SizedBox(height: 20),
          FilledButton(onPressed: _cycle.isEmpty ? null : _save, child: Text(widget.first ? 'ابدأ' : 'حفظ')),
        ],
      ),
    );
  }
}

ShiftType _fromCode(String c) => switch (c) {
  'D' => ShiftType.day,
  'E' => ShiftType.evening,
  'N' => ShiftType.night,
  _ => ShiftType.off,
};

String _code(List<ShiftType> c) => [
  for (final x in c)
    switch (x) {
      ShiftType.day => 'D',
      ShiftType.evening => 'E',
      ShiftType.night => 'N',
      ShiftType.off => 'O',
    },
].join();

class _Dot extends StatelessWidget {
  const _Dot(this.type);
  final ShiftType type;

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 16,
    margin: const EdgeInsets.only(top: 4),
    alignment: Alignment.center,
    decoration: BoxDecoration(color: type.color, borderRadius: BorderRadius.circular(4)),
    child: Text(type.letter, style: const TextStyle(fontSize: 10, color: Colors.white, height: 1)),
  );
}
