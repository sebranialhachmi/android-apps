import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/app_data.dart';
import '../data/split.dart';
import 'ui.dart';

const _splitColor = Color(0xFFF76707);

class SplitPage extends StatelessWidget {
  const SplitPage({super.key, required this.data});
  final AppData data;

  Future<void> _newGroup(BuildContext context) async {
    final name = TextEditingController();
    final members = TextEditingController();
    final each = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('طلعة أو رحلة جديدة', 'New outing or trip'), style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              autofocus: true,
              decoration: InputDecoration(labelText: tr('الاسم (مثال: عشاء الجمعة)', 'Name (e.g. Friday dinner)')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: members,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: tr('الأشخاص، كل اسم في سطر أو بفاصلة', 'People, one per line or comma-separated'),
                hintText: tr('أنا\nأحمد\nخالد', 'Me\nAhmed\nKhalid'),
              ),
            ),
            const SizedBox(height: 10),
            AmountField(
              controller: each,
              label: tr('كم يدفع كل واحد في الصندوق؟ (اختياري)', 'How much does each person put in? (optional)'),
            ),
            const SizedBox(height: 6),
            Text(
              tr(
                'مثال: 3,000 على كل واحد، والمصاريف تنقص من الصندوق تلقائيًا.',
                'e.g. 3,000 each. Expenses come out of the kitty automatically.',
              ),
              style: TextStyle(color: Brand.inkSoft, fontSize: 12),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _splitColor),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('إنشاء', 'Create')),
            ),
          ],
        ),
      ),
    );
    final list = members.text.split(RegExp(r'[\n,،]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (ok != true || name.text.trim().isEmpty || list.length < 2) {
      if (ok == true && context.mounted) showSnack(context, tr('اكتب اسمًا وشخصين على الأقل', 'Enter a name and at least two people'));
      return;
    }
    final g = Group(name: name.text.trim(), members: list, contribution: Fmt.parse(each.text) ?? 0);
    data.groups.insert(0, g);
    await data.save();
    if (context.mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => GroupPage(data: data, group: g)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) => Scaffold(
        appBar: GradientAppBarFrame(child: AppBar(title: Text(tr('تقسيم الفاتورة', 'Split the bill')))),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: _splitColor,
          onPressed: () => _newGroup(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(tr('جديد', 'New')),
        ),
        body: data.groups.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  EmptyState(
                    icon: Icons.groups_rounded,
                    title: tr('قسّم أي فاتورة', 'Split any bill'),
                    subtitle: tr(
                      'سجّل من دفع ماذا في الطلعة أو الرحلة، ونقول لك من يدفع لمن.',
                      'Record who paid what and we tell you who owes whom.',
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  for (final g in data.groups)
                    Card(
                      child: ListTile(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GroupPage(data: data, group: g),
                          ),
                        ),
                        leading: const ColorBadge(icon: Icons.groups_rounded, color: _splitColor),
                        title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(tr('${g.members.length} أشخاص', '${g.members.length} people')),
                        trailing: Text(Fmt.money(g.total), style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class GroupPage extends StatelessWidget {
  const GroupPage({super.key, required this.data, required this.group});
  final AppData data;
  final Group group;

  Future<void> _editKitty(BuildContext context) async {
    final c = TextEditingController(text: group.contribution > 0 ? Fmt.number(group.contribution) : '');
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AmountField(controller: c, autofocus: true, label: tr('كم يدفع كل واحد في الصندوق؟', 'How much does each person put in?')),
            const SizedBox(height: 6),
            Text(
              tr('اتركه فارغًا لإلغاء الصندوق.', 'Leave it empty to remove the kitty.'),
              style: TextStyle(color: Brand.inkSoft, fontSize: 12),
            ),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _splitColor),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('حفظ', 'Save')),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    group.contribution = Fmt.parse(c.text) ?? 0;
    if (!group.hasKitty) {
      for (final e in group.expenses.where((e) => e.fromKitty)) {
        e.payer = 0;
      }
    }
    await data.save();
  }

  Future<void> _expense(BuildContext context, {Expense? edit}) async {
    final title = TextEditingController(text: edit?.title ?? '');
    final amount = TextEditingController(text: edit == null ? '' : Fmt.number(edit.amount));
    var payer = edit?.payer ?? (group.hasKitty ? -1 : 0);
    final among = {...(edit?.among ?? List.generate(group.members.length, (i) => i))};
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
                TextField(
                  controller: title,
                  decoration: InputDecoration(labelText: tr('على ماذا؟ (مثال: مطعم)', 'What for? (e.g. restaurant)')),
                ),
                const SizedBox(height: 10),
                AmountField(controller: amount, autofocus: edit == null),
                const SizedBox(height: 12),
                Text(tr('من دفع؟', 'Who paid?'), style: Theme.of(ctx).textTheme.titleSmall),
                Wrap(
                  spacing: 6,
                  children: [
                    if (group.hasKitty)
                      ChoiceChip(
                        avatar: const Icon(Icons.savings_rounded, size: 18),
                        label: Text(tr('من الصندوق', 'From the kitty')),
                        selected: payer == -1,
                        onSelected: (_) => set(() => payer = -1),
                      ),
                    for (var i = 0; i < group.members.length; i++)
                      ChoiceChip(label: Text(group.members[i]), selected: payer == i, onSelected: (_) => set(() => payer = i)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(tr('بين من يتقسم؟', 'Split between'), style: Theme.of(ctx).textTheme.titleSmall),
                Wrap(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < group.members.length; i++)
                      FilterChip(
                        label: Text(group.members[i]),
                        selected: among.contains(i),
                        onSelected: (v) => set(() => v ? among.add(i) : among.remove(i)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (edit != null) ...[
                      IconButton.outlined(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => Navigator.pop(ctx, 'delete')),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: _splitColor),
                        onPressed: () => Navigator.pop(ctx, 'save'),
                        child: Text(tr('حفظ', 'Save')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (res == 'delete' && edit != null) {
      group.expenses.remove(edit);
    } else if (res == 'save') {
      final v = Fmt.parse(amount.text) ?? 0;
      if (v <= 0 || among.isEmpty) return;
      final t = title.text.trim().isEmpty ? tr('مصروف', 'Expense') : title.text.trim();
      if (edit == null) {
        group.expenses.add(Expense(title: t, amount: v, payer: payer, among: among.toList()..sort()));
      } else {
        edit
          ..title = t
          ..amount = v
          ..payer = payer
          ..among = (among.toList()..sort());
      }
    } else {
      return;
    }
    await data.save();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final t = Theme.of(context).textTheme;
        final settle = group.settle();
        final bal = group.balances();
        return Scaffold(
          appBar: GradientAppBarFrame(
            child: AppBar(
              title: Text(group.name),
              actions: [
                if (!group.hasKitty)
                  IconButton(
                    tooltip: tr('صندوق للطلعة', 'Add a kitty'),
                    icon: const Icon(Icons.savings_rounded),
                    onPressed: () => _editKitty(context),
                  ),
                IconButton(
                  tooltip: tr('مشاركة', 'Share'),
                  icon: const Icon(Icons.share_rounded),
                  onPressed: () => SharePlus.instance.share(ShareParams(text: group.summaryText())),
                ),
                IconButton(
                  tooltip: tr('حذف', 'Delete'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: tr('حذف ${group.name}؟', 'Delete ${group.name}?'),
                      destructive: true,
                      confirmText: tr('حذف', 'Delete'),
                    );
                    if (!ok) return;
                    data.groups.remove(group);
                    await data.save();
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: _splitColor,
            onPressed: () => _expense(context),
            icon: const Icon(Icons.add_rounded),
            label: Text(tr('مصروف', 'Expense')),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              HeroCard(
                color: _splitColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tr('المجموع', 'Total'), style: t.titleSmall?.copyWith(color: Colors.white70)),
                    Text(
                      Fmt.money(group.total),
                      style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      group.members.isEmpty
                          ? ''
                          : tr(
                              'على كل واحد تقريبًا ${Fmt.money(group.total / group.members.length)}',
                              'About ${Fmt.money(group.total / group.members.length)} each',
                            ),
                      style: t.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              if (group.hasKitty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const ColorBadge(icon: Icons.savings_rounded, color: _splitColor, size: 38),
                            const SizedBox(width: 10),
                            Expanded(child: Text(tr('صندوق الطلعة', 'Trip kitty'), style: t.titleMedium)),
                            TextButton(onPressed: () => _editKitty(context), child: Text(tr('تعديل', 'Edit'))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: group.kittyTotal <= 0 ? 0 : (group.kittySpent / group.kittyTotal).clamp(0, 1).toDouble(),
                            minHeight: 10,
                            color: group.kittyLeft < 0 ? expenseColor : _splitColor,
                            backgroundColor: _splitColor.withValues(alpha: .15),
                          ),
                        ),
                        const SizedBox(height: 10),
                        InfoRow(
                          tr('المجموع (${Fmt.money(group.contribution)} على كل واحد)', 'Total (${Fmt.money(group.contribution)} each)'),
                          Fmt.money(group.kittyTotal),
                        ),
                        InfoRow(tr('صُرف منه', 'Spent'), Fmt.money(group.kittySpent)),
                        InfoRow(
                          tr('الباقي', 'Left'),
                          Fmt.money(group.kittyLeft),
                          bold: true,
                          color: group.kittyLeft < 0 ? expenseColor : incomeColor,
                        ),
                        if (group.kittyLeft.abs() > 0.009)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              group.kittyLeft > 0
                                  ? tr(
                                      'لو انتهت الطلعة الآن، يرجع لكل واحد ${Fmt.money(group.kittyPerPerson)}.',
                                      'If it ended now, each person gets back ${Fmt.money(group.kittyPerPerson)}.',
                                    )
                                  : tr(
                                      'الصندوق ناقص، على كل واحد ${Fmt.money(-group.kittyPerPerson)} زيادة.',
                                      'The kitty is short. Each person owes ${Fmt.money(-group.kittyPerPerson)} more.',
                                    ),
                              style: TextStyle(color: Brand.inkSoft),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SectionTitle(tr('من يدفع لمن', 'Who pays whom')),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: settle.isEmpty
                      ? Text(
                          group.hasKitty
                              ? tr(
                                  'ما دفعه أحد من جيبه، كل المصاريف من الصندوق.',
                                  'Nobody paid out of pocket. Everything came from the kitty.',
                                )
                              : tr('الحساب متساوٍ، لا أحد عليه شيء.', 'All square, nobody owes anything.'),
                        )
                      : Column(
                          children: [
                            for (final x in settle)
                              InfoRow(
                                tr(
                                  '${group.members[x.from]} ← ${group.members[x.to]}',
                                  '${group.members[x.from]} → ${group.members[x.to]}',
                                ),
                                Fmt.money(x.amount),
                                bold: true,
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              SectionTitle(tr('الأرصدة', 'Balances')),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      for (var i = 0; i < group.members.length; i++)
                        InfoRow(
                          group.members[i],
                          '${bal[i] >= 0 ? '+' : '−'}${Fmt.money(bal[i].abs())}',
                          color: bal[i] > 0.009 ? incomeColor : (bal[i] < -0.009 ? expenseColor : null),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SectionTitle(tr('المصاريف', 'Expenses')),
              const SizedBox(height: 8),
              for (final e in group.expenses.reversed)
                Card(
                  child: ListTile(
                    onTap: () => _expense(context, edit: e),
                    title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      e.fromKitty
                          ? tr('من الصندوق', 'From the kitty')
                          : tr(
                              'دفعها ${group.members[e.payer.clamp(0, group.members.length - 1)]}',
                              'Paid by ${group.members[e.payer.clamp(0, group.members.length - 1)]}',
                            ),
                    ),
                    trailing: Text(Fmt.money(e.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
