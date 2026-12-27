import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../grades.dart';
import 'widgets.dart';

class GpaTab extends StatefulWidget {
  const GpaTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<GpaTab> createState() => _GpaTabState();
}

class _GpaTabState extends State<GpaTab> {
  late bool five;
  late List<Course> courses;
  double? prevGpa;
  double? prevHours;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    five = widget.store.getBool('gpa_five', fallback: true);
    courses = widget.store.readList('gpa').map(Course.fromJson).toList();
    if (courses.isEmpty) courses = [Course(), Course()];
    final m = widget.store.readMap('gpa_prev') ?? {};
    prevGpa = (m['g'] as num?)?.toDouble();
    prevHours = (m['h'] as num?)?.toDouble();
  }

  void _save() {
    widget.store.writeList('gpa', courses.map((e) => e.toJson()).toList());
    widget.store.writeMap('gpa_prev', {'g': prevGpa, 'h': prevHours});
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final max = five ? 5.0 : 4.0;
    final r = gpa(courses, five: five, prevGpa: prevGpa, prevHours: prevHours ?? 0);
    final shown = r.cumulative;
    final hasPrev = prevGpa != null && (prevHours ?? 0) > 0;
    return ListView(
      key: ValueKey(_gen),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        ResultCard(
          title: hasPrev ? 'المعدل التراكمي' : 'المعدل الفصلي',
          value: shown == null ? '--' : '${shown.toStringAsFixed(2)} / ${max.toStringAsFixed(0)}',
          subtitle: shown == null ? 'أضف موادك وتقديراتها' : gpaRating(shown, five: five),
          extra: hasPrev && r.term != null
              ? Text('الفصلي ${r.term!.toStringAsFixed(2)} · ساعات الفصل ${fmt2(r.hours)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 13))
              : null,
        ),
        const SizedBox(height: 12),
        GlideSegmentedButton<bool>(
          segments: const [ButtonSegment(value: true, label: Text('من 5')), ButtonSegment(value: false, label: Text('من 4'))],
          selected: {five},
          showSelectedIcon: false,
          onSelectionChanged: (v) {
            five = v.first;
            widget.store.setBool('gpa_five', five);
            setState(() {});
          },
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < courses.length; i++)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: ObjectKey(courses[i]),
                      initialValue: courses[i].name,
                      decoration: InputDecoration(hintText: 'المادة ${i + 1}', isDense: true, border: InputBorder.none),
                      onChanged: (v) {
                        courses[i].name = v;
                        _save();
                      },
                    ),
                  ),
                  DropdownButton<double>(
                    value: courses[i].hours,
                    underline: const SizedBox.shrink(),
                    items: [for (final h in [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]) DropdownMenuItem(value: h, child: Text('${fmt2(h)} س'))],
                    onChanged: (v) {
                      courses[i].hours = v ?? 3;
                      _save();
                    },
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: courses[i].grade,
                    underline: const SizedBox.shrink(),
                    items: [for (final g in gradeScale) DropdownMenuItem(value: g.$1, child: Text(g.$1, textDirection: TextDirection.ltr))],
                    onChanged: (v) {
                      courses[i].grade = v ?? 'A';
                      _save();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () {
                      courses.removeAt(i);
                      _save();
                    },
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () {
            courses.add(Course());
            _save();
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text('أضف مادة'),
        ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () async {
            final ok = await confirmDialog(context, title: 'تصفير الخانات؟', message: 'نمسح المواد والمعدل السابق.');
            if (!ok) return;
            courses = [Course(), Course()];
            prevGpa = null;
            prevHours = null;
            _gen++;
            _save();
          },
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('تصفير الخانات'),
        ),
        const SizedBox(height: 16),
        const SectionTitle('المعدل التراكمي السابق (اختياري)'),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Column(
              children: [
                Row(children: [
                  Expanded(child: Text('معدلك التراكمي', style: t.bodyLarge)),
                  NoteField(value: prevGpa, max: max, hint: '0.00', onChanged: (v) {
                    prevGpa = v;
                    _save();
                  }),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(child: Text('الساعات المجتازة', style: t.bodyLarge)),
                  NoteField(value: prevHours, max: 400, hint: '0', onChanged: (v) {
                    prevHours = v;
                    _save();
                  }),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SectionTitle('سلم التقديرات'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final g in gradeScale)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: Row(
                      children: [
                        SizedBox(width: 40, child: Text(g.$1, textDirection: TextDirection.ltr, style: t.titleSmall)),
                        Expanded(child: Text(g.$2, style: t.bodyMedium)),
                        Text(five ? fmt2(g.$3) : fmt2(g.$4), style: t.titleSmall),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text('سلّم الدرجات الشائع في الجامعات التي تعتمد نظام الساعات (من 4 أو 5). قد تختلف جامعتك قليلًا، فراجع دليلها.', style: t.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}
