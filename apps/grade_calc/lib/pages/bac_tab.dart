import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../grades.dart';
import 'widgets.dart';

class BacTab extends StatefulWidget {
  const BacTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<BacTab> createState() => _BacTabState();
}

class _BacTabState extends State<BacTab> {
  late String streamId;
  late List<Subject> subjects;

  /// يتغير عند التصفير حتى تُبنى الخانات من جديد فارغة.
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    streamId = widget.store.getString('bac_stream') ?? 'sci';
    final saved = widget.store.readList('bac_$streamId');
    subjects = saved.isEmpty ? bacSubjects(_stream) : saved.map(Subject.fromJson).toList();
  }

  Stream get _stream => bacStreams.firstWhere((s) => s.id == streamId);

  void _save() {
    widget.store.writeList('bac_$streamId', subjects.map((e) => e.toJson()).toList());
    setState(() {});
  }

  void _switch(String id) {
    widget.store.setString('bac_stream', id);
    setState(() {
      streamId = id;
      final saved = widget.store.readList('bac_$id');
      subjects = saved.isEmpty ? bacSubjects(_stream) : saved.map(Subject.fromJson).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final r = weightedAverage(subjects);
    final avg = r.average;
    return ListView(
      key: ValueKey('$streamId-$_gen'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        ResultCard(
          title: 'معدل البكالوريا · ${_stream.name}',
          value: avg == null ? '--' : fmt2(avg),
          subtitle: avg == null
              ? 'اكتب نقاطك من 20'
              : '${avg >= 10 ? 'ناجح' : 'راسب'} · ${mention(avg)}${r.missing > 0 ? ' · باقي ${r.missing} مواد' : ''}',
          extra: Text('مجموع المعاملات ${fmt2(r.coefTotal)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final s in bacStreams)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(label: Text(s.name), selected: s.id == streamId, onSelected: (_) => _switch(s.id)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final s in subjects)
          SubjectRow(
            subject: s,
            onChanged: _save,
            onEditCoef: () async {
              final v = await askCoef(context, s.coef);
              if (v != null && v > 0) {
                s.coef = v;
                _save();
              }
            },
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final ok = await confirmDialog(context, title: 'تصفير الخانات؟', message: 'نمسح كل نقاط هذه الشعبة ونرجع المعاملات الرسمية.');
                  if (!ok) return;
                  subjects = bacSubjects(_stream);
                  _gen++;
                  _save();
                },
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('تصفير الخانات'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: avg == null
                    ? null
                    : () async {
                        await SharePlus.instance.share(ShareParams(text: 'معدلي في البكالوريا (${_stream.name}): ${fmt2(avg)} - ${mention(avg)}'));
                        AdsService.instance.showInterstitialAtBreak();
                      },
                icon: const Icon(Icons.share_rounded),
                label: const Text('شارك'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text('المعاملات حسب القرار الوزاري 186، المعمول به لبكالوريا 2027 بعد إلغاء تعديلات القرار 20. اضغط على المعامل لتعديله.',
            style: t.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}
