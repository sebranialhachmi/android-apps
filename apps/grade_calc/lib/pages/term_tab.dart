import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../grades.dart';
import 'widgets.dart';

/// معدل الفصل لأي مستوى: مواد ومعاملات يضيفها المستخدم.
class TermTab extends StatefulWidget {
  const TermTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<TermTab> createState() => _TermTabState();
}

class _TermTabState extends State<TermTab> {
  int _gen = 0;
  late List<Subject> subjects;

  @override
  void initState() {
    super.initState();
    subjects = widget.store.readList('term').map(Subject.fromJson).toList();
  }

  void _save() {
    widget.store.writeList('term', subjects.map((e) => e.toJson()).toList());
    setState(() {});
  }

  Future<void> _add() async {
    final name = TextEditingController();
    final coef = TextEditingController(text: '1');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مادة جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name, autofocus: true, decoration: const InputDecoration(labelText: 'اسم المادة')),
            const SizedBox(height: 10),
            TextField(controller: coef, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'المعامل')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('أضف')),
        ],
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    subjects.add(Subject(name.text.trim(), double.tryParse(coef.text.replaceAll(',', '.')) ?? 1));
    _save();
  }

  Future<void> _subjectHelper() async {
    double? ev, f1, f2, ex;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final t = Theme.of(ctx).textTheme;
          final tests = [f1, f2].whereType<double>().toList();
          final res = (ev != null && ex != null) ? subjectTermAverage(evaluation: ev!, tests: tests, exam: ex!) : null;
          Widget row(String label, double? v, ValueChanged<double?> on) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [Expanded(child: Text(label, style: t.bodyLarge)), NoteField(value: v, onChanged: (x) => set(() => on(x)))]),
              );
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('معدل مادة في الفصل', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                row('التقويم المستمر', ev, (x) => ev = x),
                row('الفرض الأول', f1, (x) => f1 = x),
                row('الفرض الثاني (إن وجد)', f2, (x) => f2 = x),
                row('الاختبار', ex, (x) => ex = x),
                const SizedBox(height: 12),
                Text(res == null ? 'اكتب التقويم والاختبار على الأقل' : 'معدل المادة: ${fmt2(res)}',
                    textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(color: Brand.green, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('(التقويم + معدل الفروض + الاختبار × 2) ÷ 4', textAlign: TextAlign.center, style: t.bodySmall),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = weightedAverage(subjects);
    final avg = r.average;
    return ListView(
      key: ValueKey(_gen),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        ResultCard(
          title: 'معدل الفصل',
          value: avg == null ? '--' : fmt2(avg),
          subtitle: avg == null ? 'أضف موادك ومعاملاتها' : mention(avg),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: _subjectHelper, icon: const Icon(Icons.calculate_rounded), label: const Text('احسب معدل مادة من الفروض والاختبار')),
        const SizedBox(height: 8),
        if (subjects.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('أضف موادك بالمعاملات التي في كشف نقاطك، ويصلح هذا للابتدائي والمتوسط والثانوي والجامعة (نظام LMD).', textAlign: TextAlign.center, style: t.bodyMedium),
          ),
        for (var i = 0; i < subjects.length; i++)
          SubjectRow(
            subject: subjects[i],
            onChanged: _save,
            onEditCoef: () async {
              final v = await askCoef(context, subjects[i].coef);
              if (v != null && v > 0) {
                subjects[i].coef = v;
                _save();
              }
            },
            onDelete: () {
              subjects.removeAt(i);
              _save();
            },
          ),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add_rounded), label: const Text('أضف مادة')),
        if (subjects.any((s) => s.note != null)) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final ok = await confirmDialog(context, title: 'تصفير الخانات؟', message: 'نمسح النقاط ونترك المواد ومعاملاتها.');
              if (!ok) return;
              for (final s in subjects) {
                s.note = null;
              }
              _gen++;
              _save();
            },
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('تصفير الخانات'),
          ),
        ],
      ],
    );
  }
}
