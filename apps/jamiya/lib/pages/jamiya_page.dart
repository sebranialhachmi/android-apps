import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import 'edit_sheet.dart';

class JamiyaPage extends StatefulWidget {
  const JamiyaPage({super.key, required this.jamiya, required this.onChanged});
  final Jamiya jamiya;
  final Future<void> Function() onChanged;

  @override
  State<JamiyaPage> createState() => _JamiyaPageState();
}

class _JamiyaPageState extends State<JamiyaPage> {
  late Jamiya j = widget.jamiya;

  Future<void> _edit() async {
    final r = await showJamiyaSheet(context, initial: j);
    if (r == null) return;
    // نحدّث نفس الكائن حتى تبقى القائمة في الصفحة الرئيسية صحيحة.
    setState(() {
      j
        ..name = r.name
        ..amount = r.amount
        ..startYear = r.startYear
        ..startMonth = r.startMonth
        ..payDay = r.payDay
        ..currency = r.currency
        ..remind = r.remind;
      j.members
        ..clear()
        ..addAll(r.members);
    });
    await widget.onChanged();
  }

  Future<void> _openMonth(int k) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('الشهر ${k + 1} · ${Fmt.date(j.dateOf(k))}', style: Theme.of(c).textTheme.titleLarge),
            Text('يستلم ${j.members[k]} · المجموع ${Fmt.money(j.collected(k), j.currency)} من ${Fmt.money(j.pot, j.currency)}'),
            const SizedBox(height: 8),
            for (var i = 0; i < j.months; i++)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(j.members[i]),
                subtitle: i == k ? const Text('صاحب الدور') : null,
                value: j.isPaid(k, i),
                onChanged: (_) {
                  set(() => j.togglePaid(k, i));
                  setState(() {});
                  widget.onChanged();
                },
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('سُلّم المبلغ لـ ${j.members[k]}'),
              value: j.received.contains(k),
              onChanged: (v) {
                set(() => v ? j.received.add(k) : j.received.remove(k));
                setState(() {});
                widget.onChanged();
              },
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.share),
              label: const Text('مشاركة حالة الشهر'),
              onPressed: () => SharePlus.instance.share(ShareParams(text: j.monthText(k))),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final cur = j.currentMonth(now);
    final scheme = Theme.of(context).colorScheme;
    return AdScaffold(
      appBar: AppBar(
        title: Text(j.name),
        actions: [
          IconButton(tooltip: 'تعديل', icon: const Icon(Icons.edit_outlined), onPressed: _edit),
          if (cur >= 0 && cur < j.months)
            IconButton(
              tooltip: 'مشاركة',
              icon: const Icon(Icons.share),
              onPressed: () => SharePlus.instance.share(ShareParams(text: j.monthText(cur))),
            ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(8), children: [
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('القسط ${Fmt.money(j.amount, j.currency)} · ${j.months} أعضاء'),
              Text('كل دور يستلم ${Fmt.money(j.pot, j.currency)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('تم التسليم في ${j.received.length} من ${j.months} أشهر'),
            ]),
          ),
        ),
        for (var k = 0; k < j.months; k++)
          Card(
            color: k == cur ? scheme.secondaryContainer : null,
            child: ListTile(
              leading: CircleAvatar(
                child: j.received.contains(k) ? const Icon(Icons.check) : Text('${k + 1}'),
              ),
              title: Text(j.members[k]),
              subtitle: Text('${Fmt.date(j.dateOf(k))} · دفع ${j.paidCount(k)} من ${j.months}'),
              trailing: k == cur ? const Text('الدور الحالي') : null,
              onTap: () => _openMonth(k),
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('التطبيق للمتابعة فقط ولا يحوّل أموالًا.', style: TextStyle(fontSize: 12)),
        ),
      ]),
    );
  }
}
