import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../goals.dart';

Future<Goal?> showGoalSheet(BuildContext context, {Goal? initial}) => showModalBottomSheet<Goal>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _GoalSheet(initial: initial),
    );

class _GoalSheet extends StatefulWidget {
  const _GoalSheet({this.initial});
  final Goal? initial;

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _target = TextEditingController(text: widget.initial == null ? '' : Fmt.number(widget.initial!.target));
  late DateTime? _deadline = widget.initial?.deadline;
  late int _icon = widget.initial?.icon ?? 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.initial == null ? 'هدف جديد' : 'تعديل الهدف', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم الهدف', hintText: 'مثلًا: سيارة جديدة')),
          const SizedBox(height: 10),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'المبلغ المطلوب', suffixText: 'ر.س'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.event_rounded),
            label: Text(_deadline == null ? 'موعد الوصول (اختياري)' : 'الموعد: ${Fmt.date(_deadline!)}'),
            onPressed: () async {
              final now = DateTime.now();
              final d = await showDatePicker(
                context: context,
                firstDate: now,
                lastDate: DateTime(now.year + 30),
                initialDate: _deadline != null && _deadline!.isAfter(now) ? _deadline! : DateTime(now.year + 1, now.month, now.day),
              );
              if (d != null) setState(() => _deadline = d);
            },
          ),
          if (_deadline != null)
            TextButton(onPressed: () => setState(() => _deadline = null), child: const Text('بدون موعد')),
          const SizedBox(height: 12),
          const Text('الأيقونة'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (var i = 0; i < goalIcons.length; i++)
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => _icon = i),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: i == _icon ? Brand.green : Brand.mintSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(goalIcons[i], color: i == _icon ? Colors.white : Brand.greenDark),
                ),
              ),
          ]),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              final target = Fmt.parse(_target.text) ?? 0;
              if (_name.text.trim().isEmpty || target <= 0) {
                showSnack(context, 'اكتب اسم الهدف والمبلغ');
                return;
              }
              final g = widget.initial;
              if (g != null) {
                g
                  ..name = _name.text.trim()
                  ..target = target
                  ..deadline = _deadline
                  ..icon = _icon;
                Navigator.pop(context, g);
              } else {
                Navigator.pop(context, Goal(id: newId(), name: _name.text.trim(), target: target, deadline: _deadline, icon: _icon));
              }
            },
            child: const Text('حفظ'),
          ),
        ]),
      ),
    );
  }
}
