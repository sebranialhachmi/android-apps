import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/extras.dart';
import '../data/models.dart';
import 'ui.dart';

const installmentColor = Color(0xFF7950F2);

/// إضافة أو تعديل هدف بالأقساط.
Future<void> showInstallmentSheet(BuildContext context, AppData d, {Installment? edit}) async {
  final name = TextEditingController(text: edit?.name ?? '');
  final total = TextEditingController(text: edit == null ? '' : Fmt.number(edit.total));
  final monthly = TextEditingController(text: edit == null ? '' : Fmt.number(edit.monthly));
  final already = TextEditingController();
  var day = edit?.payDay ?? DateTime.now().day.clamp(1, 28);
  var remind = edit?.remind ?? true;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final t = Fmt.parse(total.text) ?? 0, m = Fmt.parse(monthly.text) ?? 0;
        final months = m > 0 && t > 0 ? (t / m).ceil() : 0;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(edit == null ? tr('هدف بالأقساط', 'Instalment goal') : tr('تعديل', 'Edit'), style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  tr('مثل جوال بـ10,000 تدفع منه 1,000 كل شهر. أذكّرك بكل قسط وأحسب لك الباقي.', 'Like a phone for 10,000 paid 1,000 a month. I remind you of each instalment and track what is left.'),
                  style: TextStyle(color: Brand.inkSoft),
                ),
                const SizedBox(height: 12),
                TextField(controller: name, decoration: InputDecoration(labelText: tr('ما هو؟ مثل: الجوال الجديد', 'What is it? e.g. New phone'))),
                const SizedBox(height: 10),
                TextField(
                  controller: total,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => set(() {}),
                  decoration: InputDecoration(labelText: tr('المبلغ الكامل', 'Full amount'), suffixText: Fmt.currency),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: monthly,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => set(() {}),
                  decoration: InputDecoration(labelText: tr('القسط الشهري', 'Monthly instalment'), suffixText: Fmt.currency),
                ),
                if (months > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(tr('يكتمل في $months ${months == 1 ? 'شهر' : 'أشهر'}', 'Done in $months months'), style: TextStyle(color: Brand.inkSoft)),
                  ),
                if (edit == null) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: already,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: tr('دفعت منه حتى الآن (اختياري)', 'Already paid (optional)'), suffixText: Fmt.currency),
                  ),
                ],
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_rounded),
                  title: Text(tr('يوم القسط في الشهر', 'Day of the month')),
                  trailing: DropdownButton<int>(
                    value: day,
                    underline: const SizedBox(),
                    items: [for (var i = 1; i <= 28; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                    onChanged: (v) => set(() => day = v ?? day),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: remind,
                  onChanged: (v) => set(() => remind = v),
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: Text(tr('ذكّرني كل شهر', 'Remind me every month')),
                ),
                const SizedBox(height: 8),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حفظ', 'Save'))),
              ],
            ),
          ),
        );
      },
    ),
  );
  final t = Fmt.parse(total.text) ?? 0, m = Fmt.parse(monthly.text) ?? 0;
  if (ok != true || name.text.trim().isEmpty || t <= 0 || m <= 0) return;
  if (remind) await Reminders.instance.requestPermission().catchError((_) => false);
  if (edit == null) {
    final i = Installment(name: name.text.trim(), total: t, monthly: m, payDay: day, remind: remind);
    final a = Fmt.parse(already.text) ?? 0;
    if (a > 0) i.payments.add(AccountMove(amount: a, note: tr('مدفوع من قبل', 'Paid before')));
    d.installments.add(i);
  } else {
    edit
      ..name = name.text.trim()
      ..total = t
      ..monthly = m
      ..payDay = day
      ..remind = remind;
  }
  await d.save();
}

/// يسجّل قسطًا ويحتفل عند تجاوز النصف أو الاكتمال.
Future<void> payInstallment(BuildContext context, AppData d, Installment i, {double? amount, bool asExpense = true}) async {
  final before = i.progress;
  final v = amount ?? (i.monthly < i.left ? i.monthly : i.left);
  if (v <= 0) return;
  i.payments.add(AccountMove(amount: v));
  if (asExpense) {
    d.txns.add(Txn(type: TxnType.expense, amount: v, categoryId: 'bills', note: tr('قسط ${i.name}', '${i.name} instalment')));
  }
  await d.save();
  if (!context.mounted) return;
  if (i.done) {
    await celebrate(context, tr('مبروك! أكملت ${i.name}', 'Congrats! ${i.name} is paid off'), tr('دفعت ${Fmt.money(i.total)} كاملة. التزامك يستحق التقدير.', 'You paid all ${Fmt.money(i.total)}. That took commitment.'));
  } else if (before < .5 && i.progress >= .5) {
    await celebrate(context, tr('تجاوزت النصف!', 'Past halfway!'), tr('دفعت ${(i.progress * 100).floor()}% من ${i.name}. باقي ${Fmt.money(i.left)}.', 'You have paid ${(i.progress * 100).floor()}% of ${i.name}. ${Fmt.money(i.left)} left.'));
  } else {
    showSnack(context, tr('سجّلت القسط. باقي ${Fmt.money(i.left)}.', 'Instalment recorded. ${Fmt.money(i.left)} left.'));
  }
}

/// بطاقة الهدف في قائمة الاشتراكات.
class InstallmentCard extends StatelessWidget {
  const InstallmentCard({super.key, required this.data, required this.item});
  final AppData data;
  final Installment item;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final due = item.nextDue(now);
    final paidNow = item.paidIn(now);
    final today = DateTime(now.year, now.month, now.day);
    String sub;
    if (item.done) {
      sub = tr('اكتمل 🎉', 'Paid off 🎉');
    } else if (paidNow) {
      sub = tr('دفعت قسط هذا الشهر · القادم ${due!.day}/${due.month}', 'Paid this month · next ${due.day}/${due.month}');
    } else if (due != null && due.isBefore(today)) {
      sub = tr('قسط هذا الشهر لم يُسجَّل بعد', 'This month is not recorded yet');
    } else {
      sub = tr('القسط القادم يوم ${item.payDay} · ${Fmt.money(item.monthly)}', 'Next on day ${item.payDay} · ${Fmt.money(item.monthly)}');
    }
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InstallmentPage(data: data, item: item))),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const ColorBadge(icon: Icons.flag_rounded, color: installmentColor, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text(sub, style: TextStyle(color: Brand.inkSoft, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  if (!item.done && !paidNow)
                    TextButton(onPressed: () => payInstallment(context, data, item), child: Text(tr('دفعته', 'Paid'))),
                ],
              ),
              const SizedBox(height: 10),
              GoalProgress(done: item.paid, target: item.total, color: installmentColor, compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

class InstallmentPage extends StatelessWidget {
  const InstallmentPage({super.key, required this.data, required this.item});
  final AppData data;
  final Installment item;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final t = Theme.of(context).textTheme;
        final i = item;
        final pays = i.payments.reversed.toList();
        return Scaffold(
          appBar: GradientAppBarFrame(
            child: AppBar(
              title: Text(i.name),
              actions: [
                IconButton(tooltip: tr('تعديل', 'Edit'), icon: const Icon(Icons.edit_rounded), onPressed: () => showInstallmentSheet(context, data, edit: i)),
                IconButton(
                  tooltip: tr('حذف', 'Delete'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: tr('حذف ${i.name}؟', 'Delete ${i.name}?'),
                      message: tr('يُحذف الهدف وتذكيراته. المصاريف التي سجّلتها تبقى.', 'The goal and its reminders are removed. Recorded expenses stay.'),
                      destructive: true,
                      confirmText: tr('حذف', 'Delete'),
                    );
                    if (!ok) return;
                    data.installments.remove(i);
                    await data.save();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              HeroCard(
                color: installmentColor,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('دفعت', 'Paid'), style: t.titleSmall?.copyWith(color: Colors.white70)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(Fmt.money(i.paid), style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          ),
                          Text(
                            i.done
                                ? tr('من ${Fmt.money(i.total)}، اكتمل', 'of ${Fmt.money(i.total)}, done')
                                : tr('من ${Fmt.money(i.total)} · باقي ${i.monthsLeft} ${i.monthsLeft == 1 ? 'قسط' : 'أقساط'}', 'of ${Fmt.money(i.total)} · ${i.monthsLeft} left'),
                            style: t.bodyMedium?.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.flag_rounded, size: 46, color: Colors.white60),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GoalProgress(done: i.paid, target: i.total, color: installmentColor),
              const SizedBox(height: 12),
              if (!i.done)
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: installmentColor),
                        onPressed: () => payInstallment(context, data, i),
                        icon: const Icon(Icons.check_rounded),
                        label: Text(tr('دفعت القسط', 'Paid instalment')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () async {
                          final c = TextEditingController();
                          final v = await showDialog<double>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(tr('مبلغ آخر', 'Other amount')),
                              content: TextField(controller: c, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(suffixText: Fmt.currency)),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('إلغاء', 'Cancel'))),
                                FilledButton(onPressed: () => Navigator.pop(ctx, Fmt.parse(c.text)), child: Text(tr('سجّل', 'Record'))),
                              ],
                            ),
                          );
                          if (v != null && v > 0 && context.mounted) await payInstallment(context, data, i, amount: v);
                        },
                        child: Text(tr('مبلغ آخر', 'Other amount')),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 6),
              Text(
                tr('كل قسط تسجّله يُضاف إلى مصاريفك في فئة الفواتير.', 'Each instalment you record is added to your spending under Bills.'),
                textAlign: TextAlign.center,
                style: t.bodySmall,
              ),
              const SizedBox(height: 16),
              SectionTitle(tr('الأقساط المدفوعة', 'Payments')),
              const SizedBox(height: 6),
              for (final p in pays)
                Card(
                  child: ListTile(
                    title: Text(p.note.isEmpty ? tr('قسط', 'Instalment') : p.note),
                    subtitle: Text(Fmt.date(p.date)),
                    trailing: Text(Fmt.money(p.amount), style: TextStyle(fontWeight: FontWeight.w800, color: vivid(installmentColor))),
                    onLongPress: () async {
                      final ok = await confirmDialog(context, title: tr('حذف هذا القسط؟', 'Remove this payment?'), destructive: true, confirmText: tr('حذف', 'Delete'));
                      if (!ok) return;
                      i.payments.remove(p);
                      await data.save();
                    },
                  ),
                ),
              if (pays.isEmpty) Text(tr('لا أقساط بعد.', 'No payments yet.'), textAlign: TextAlign.center, style: TextStyle(color: Brand.inkSoft)),
            ],
          ),
        );
      },
    );
  }
}
