import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../baloot.dart';

/// ورقة إدخال الجولة. ترجع (نقاطنا، نقاطهم، الوصف، فائز القهوة).
Future<(int, int, String, int?)?> showHandSheet(BuildContext context, List<String> names) {
  return showModalBottomSheet<(int, int, String, int?)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _HandSheet(names: names),
  );
}

class _HandSheet extends StatefulWidget {
  const _HandSheet({required this.names});
  final List<String> names;

  @override
  State<_HandSheet> createState() => _HandSheetState();
}

class _HandSheetState extends State<_HandSheet> {
  final h = HandInput();
  bool manual = false;
  final _pts = TextEditingController();
  final _manA = TextEditingController();
  final _manB = TextEditingController();

  @override
  void dispose() {
    _pts.dispose();
    _manA.dispose();
    _manB.dispose();
    super.dispose();
  }

  void _setMode(Mode m) => setState(() {
        h.mode = m;
        h.projects0.removeWhere((p) => !projectAllowed(p, m));
        h.projects1.removeWhere((p) => !projectAllowed(p, m));
        if (m == Mode.sun && (h.dbl == Double.triple || h.dbl == Double.four)) h.dbl = Double.double;
        h.points0 = h.points0.clamp(0, handTotal(m));
        _pts.text = h.points0 == 0 ? '' : '${h.points0}';
      });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final n = widget.names;
    final r = manual ? null : scoreHand(h);
    Widget label(String s) => Padding(padding: const EdgeInsets.only(top: 14, bottom: 6), child: Text(s, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)));
    Widget projects(int team) {
      final list = team == 0 ? h.projects0 : h.projects1;
      return Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final p in Project.values.where((p) => projectAllowed(p, h.mode)))
            InputChip(
              label: Text('${projectNames[p]} ${list.where((x) => x == p).length > 1 ? '×${list.where((x) => x == p).length}' : ''}'),
              selected: list.contains(p),
              onPressed: () => setState(() => list.add(p)),
              onDeleted: list.contains(p) ? () => setState(() => list.remove(p)) : null,
            ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('جولة جديدة', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
                FilterChip(label: const Text('إدخال يدوي'), selected: manual, onSelected: (v) => setState(() => manual = v)),
              ],
            ),
            if (manual) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _numField(_manA, n[0])),
                const SizedBox(width: 12),
                Expanded(child: _numField(_manB, n[1])),
              ]),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final a = int.tryParse(_manA.text) ?? 0, b = int.tryParse(_manB.text) ?? 0;
                  if (a == 0 && b == 0) return;
                  Navigator.pop(context, (a, b, 'يدوي', null));
                },
                child: const Text('أضف الجولة'),
              ),
            ] else ...[
              label('نوع اللعب'),
              GlideSegmentedButton<Mode>(
                segments: const [ButtonSegment(value: Mode.sun, label: Text('صن')), ButtonSegment(value: Mode.hokum, label: Text('حكم'))],
                selected: {h.mode},
                showSelectedIcon: false,
                onSelectionChanged: (v) => _setMode(v.first),
              ),
              label('المشتري'),
              GlideSegmentedButton<int>(
                segments: [ButtonSegment(value: 0, label: Text(n[0])), ButtonSegment(value: 1, label: Text(n[1]))],
                selected: {h.buyer},
                showSelectedIcon: false,
                onSelectionChanged: (v) => setState(() => h.buyer = v.first),
              ),
              label('المضاعفة'),
              Wrap(
                spacing: 6,
                children: [
                  for (final d in Double.values.where((d) => h.mode == Mode.hokum || (d != Double.triple && d != Double.four)))
                    ChoiceChip(label: Text(doubleName(d)), selected: h.dbl == d, onSelected: (_) => setState(() => h.dbl = d)),
                ],
              ),
              label('الكبوت (أخذ كل الأكلات)'),
              Wrap(
                spacing: 6,
                children: [
                  ChoiceChip(label: const Text('لا'), selected: h.kaboot == null, onSelected: (_) => setState(() => h.kaboot = null)),
                  ChoiceChip(label: Text(n[0]), selected: h.kaboot == 0, onSelected: (_) => setState(() => h.kaboot = 0)),
                  ChoiceChip(label: Text(n[1]), selected: h.kaboot == 1, onSelected: (_) => setState(() => h.kaboot = 1)),
                ],
              ),
              if (h.kaboot == null) ...[
                label('أكلات ${n[0]} (من ${handTotal(h.mode)})'),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pts,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(hintText: '0'),
                        onChanged: (v) => setState(() => h.points0 = (int.tryParse(v) ?? 0).clamp(0, handTotal(h.mode))),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text('${n[1]}: ${h.points1}', textAlign: TextAlign.center, style: t.titleMedium)),
                  ],
                ),
              ],
              label('مشاريع ${n[0]}'),
              projects(0),
              label('مشاريع ${n[1]}'),
              projects(1),
              const SizedBox(height: 16),
              if (r!.tie) ...[
                Text('تعادل في النقاط: من كسب الجولة؟', textAlign: TextAlign.center, style: t.titleSmall),
                const SizedBox(height: 6),
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: () => setState(() => h.tieWinner = 0), child: Text(n[0]))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton(onPressed: () => setState(() => h.tieWinner = 1), child: Text(n[1]))),
                ]),
              ] else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Brand.mintSoft, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    children: [
                      Text(r.note, style: t.labelLarge?.copyWith(color: Brand.greenDark)),
                      const SizedBox(height: 4),
                      Text('${n[0]} ${r.score0}   ·   ${r.score1} ${n[1]}', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: r.tie ? null : () => Navigator.pop(context, (r.score0, r.score1, '${h.mode == Mode.sun ? 'صن' : 'حكم'} · ${r.note}', r.gahwaWinner)),
                child: const Text('أضف الجولة'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _numField(TextEditingController c, String name) => TextField(
        controller: c,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(labelText: name),
      );
}
