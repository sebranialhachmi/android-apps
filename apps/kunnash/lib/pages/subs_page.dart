import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../data/subs.dart';
import 'installment_pages.dart';
import 'ui.dart';

Future<void> showSubSheet(BuildContext context, AppData data, {Subscription? s}) async {
  final name = TextEditingController(text: s?.name ?? '');
  final amount = TextEditingController(text: s == null ? '' : Fmt.number(s.amount));
  var cycle = s?.cycle ?? Cycle.monthly;
  var start = s?.startDate ?? DateTime.now();
  final res = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s == null ? tr('اشتراك جديد', 'New subscription') : tr('تعديل الاشتراك', 'Edit subscription'),
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [for (final p in servicePresets.take(10)) ActionChip(label: Text(p), onPressed: () => set(() => name.text = p))],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: name,
                decoration: InputDecoration(labelText: tr('اسم الخدمة', 'Service name')),
              ),
              const SizedBox(height: 10),
              AmountField(controller: amount),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in Cycle.values)
                    ChoiceChip(label: Text(cycleLabel(c)), selected: cycle == c, onSelected: (_) => set(() => cycle = c)),
                ],
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_rounded),
                label: Text(tr('تاريخ الخصم: ${Fmt.date(start)}', 'Billing date: ${Fmt.date(start)}')),
                onPressed: () async {
                  final p = await showDatePicker(context: ctx, initialDate: start, firstDate: DateTime(2015), lastDate: DateTime(2035));
                  if (p != null) set(() => start = p);
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (s != null) ...[
                    IconButton.outlined(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => Navigator.pop(ctx, 'delete')),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: Text(tr('حفظ', 'Save'))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (res == 'delete' && s != null) {
    data.subs.remove(s);
  } else if (res == 'save') {
    final v = Fmt.parse(amount.text) ?? 0;
    if (name.text.trim().isEmpty || v <= 0) return;
    if (s == null) {
      data.subs.add(Subscription(id: newId(), name: name.text.trim(), amount: v, cycle: cycle, startDate: start));
    } else {
      s
        ..name = name.text.trim()
        ..amount = v
        ..cycle = cycle
        ..startDate = start;
    }
  } else {
    return;
  }
  await data.save();
}

class SubsTab extends StatelessWidget {
  const SubsTab({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final totals = Totals.of(data.subs);
    final list = [...data.subs]..sort((a, b) => a.daysLeft(now).compareTo(b.daysLeft(now)));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        HeroCard(
          color: const Color(0xFF4263EB),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('تدفع شهريًا', 'You pay monthly'), style: t.titleSmall?.copyWith(color: Colors.white70)),
                    Text(
                      Fmt.money(totals.monthly),
                      style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      tr('${Fmt.money(totals.yearly)} في السنة', '${Fmt.money(totals.yearly)} a year'),
                      style: t.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.autorenew_rounded, size: 46, color: Colors.white54),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: SectionTitle(tr('أهدافي بالأقساط', 'Instalment goals'))),
            TextButton.icon(
              onPressed: () => showInstallmentSheet(context, data),
              icon: const Icon(Icons.add_rounded),
              label: Text(tr('هدف بالأقساط', 'Instalment goal')),
            ),
          ],
        ),
        if (data.installments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              tr('اشتريت شيئًا بالتقسيط؟ أضفه هنا، وأذكّرك بكل قسط وأريك كم بقي.', 'Bought something in instalments? Add it here and I will remind you and show what is left.'),
              style: TextStyle(color: Brand.inkSoft),
            ),
          )
        else
          for (final i in [...data.installments]..sort((a, b) => (a.done ? 1 : 0).compareTo(b.done ? 1 : 0)))
            InstallmentCard(data: data, item: i),
        const SizedBox(height: 12),
        SectionTitle(tr('اشتراكاتي', 'Subscriptions')),
        const SizedBox(height: 6),
        if (list.isEmpty)
          EmptyState(
            icon: Icons.subscriptions_rounded,
            title: tr('لا اشتراكات بعد', 'No subscriptions yet'),
            subtitle: tr(
              'أضف Netflix وباقة الجوال وغيرها، ونذكّرك كم تدفع.',
              'Add Netflix, your phone plan and others to see what you pay.',
            ),
          )
        else
          for (final s in list)
            Card(
              child: ListTile(
                onTap: () => showSubSheet(context, data, s: s),
                leading: const ColorBadge(icon: Icons.autorenew_rounded, color: Color(0xFF4263EB)),
                title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  '${cycleLabel(s.cycle)} · ${s.daysLeft(now) == 0 ? tr('يتجدد اليوم', 'Renews today') : tr('يتجدد بعد ${s.daysLeft(now)} يوم', 'Renews in ${s.daysLeft(now)} days')}',
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Fmt.money(s.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
                    InkWell(
                      onTap: () async {
                        await data.addTxn(Txn(type: TxnType.expense, amount: s.amount, categoryId: 'bills', note: s.name));
                        if (context.mounted) showSnack(context, tr('سجّلته مصروفًا في فواتير', 'Recorded as a bill'));
                      },
                      child: Text(
                        tr('دفعته', 'Paid'),
                        style: TextStyle(color: Brand.green, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}


/// اختيار ما يُضاف: اشتراك يتجدد أو هدف بالأقساط.
Future<void> showSubsAddSheet(BuildContext context, AppData d) async {
  final pick = await showModalBottomSheet<int>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.autorenew_rounded),
            title: Text(tr('اشتراك يتجدد', 'Recurring subscription')),
            subtitle: Text(tr('Netflix، باقة الجوال، النادي…', 'Netflix, phone plan, gym…')),
            onTap: () => Navigator.pop(ctx, 0),
          ),
          ListTile(
            leading: const Icon(Icons.flag_rounded),
            title: Text(tr('هدف بالأقساط', 'Instalment goal')),
            subtitle: Text(tr('شيء تدفعه كل شهر حتى يكتمل', 'Something you pay monthly until done')),
            onTap: () => Navigator.pop(ctx, 1),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  if (pick == 0) showSubSheet(context, d);
  if (pick == 1) showInstallmentSheet(context, d);
}

/// «اشتراكاتي» صفحة مستقلة (من اختصارات الرئيسية والمزيد).
class SubsPage extends StatelessWidget {
  const SubsPage({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('اشتراكاتي', 'Subscriptions')))),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showSubsAddSheet(context, data),
          icon: const Icon(Icons.add_rounded),
          label: Text(tr('إضافة', 'Add')),
        ),
        body: ListenableBuilder(listenable: data, builder: (context, _) => SubsTab(data: data)),
      );
}
