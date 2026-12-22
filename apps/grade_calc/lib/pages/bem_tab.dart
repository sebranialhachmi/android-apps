import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../grades.dart';
import 'widgets.dart';

class BemTab extends StatefulWidget {
  const BemTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<BemTab> createState() => _BemTabState();
}

class _BemTabState extends State<BemTab> {
  int _gen = 0;
  late List<Subject> subjects;
  double? annual;

  @override
  void initState() {
    super.initState();
    final saved = widget.store.readList('bem');
    subjects = saved.isEmpty ? bemSubjects() : saved.map(Subject.fromJson).toList();
    final a = widget.store.getString('bem_annual');
    annual = a == null ? null : double.tryParse(a);
  }

  void _save() {
    widget.store.writeList('bem', subjects.map((e) => e.toJson()).toList());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = weightedAverage(subjects);
    final avg = r.average;
    final tr = avg == null ? null : bemTransfer(avg, annual);
    String sub;
    if (avg == null) {
      sub = 'اكتب نقاطك من 20';
    } else if (tr!.passedBem) {
      sub = 'ناجح في الشهادة · ${mention(avg)}';
    } else if (tr.rescue != null) {
      sub = 'معدل الإنقاذ ${fmt2(tr.rescue!)} · ${tr.moves ? 'تنتقل إلى الثانوي' : 'إعادة السنة'}';
    } else {
      sub = 'دون 10: اكتب معدلك السنوي لنحسب معدل الإنقاذ';
    }
    return ListView(
      key: ValueKey(_gen),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        ResultCard(
          title: 'معدل شهادة التعليم المتوسط',
          value: avg == null ? '--' : fmt2(avg),
          subtitle: r.missing > 0 && avg != null ? '$sub · باقي ${r.missing} مواد' : sub,
        ),
        const SizedBox(height: 14),
        for (final s in subjects)
          SubjectRow(
            subject: s,
            onChanged: _save,
            onEditCoef: s.bonusOnly
                ? null
                : () async {
                    final v = await askCoef(context, s.coef);
                    if (v != null && v > 0) {
                      s.coef = v;
                      _save();
                    }
                  },
          ),
        Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Expanded(child: Text('المعدل السنوي العام (للإنقاذ)', style: t.bodyLarge)),
                NoteField(
                  value: annual,
                  onChanged: (v) {
                    annual = v;
                    widget.store.setString('bem_annual', v?.toString() ?? '');
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final ok = await confirmDialog(context, title: 'تصفير الخانات؟', message: 'نمسح كل النقاط والمعدل السنوي.');
            if (!ok) return;
            subjects = bemSubjects();
            annual = null;
            widget.store.setString('bem_annual', '');
            _gen++;
            _save();
          },
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('تصفير الخانات'),
        ),
        const SizedBox(height: 10),
        Text('مجموع المعاملات 25 (و27 مع الأمازيغية). التربية التشكيلية والموسيقية بلا معامل: تُضاف النقاط فوق 10 فقط. من لم ينجح في الشهادة ينتقل إن بلغ (معدل الشهادة + المعدل السنوي) ÷ 2 عشرة.',
            style: t.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}
