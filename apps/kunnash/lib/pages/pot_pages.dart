import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import 'txn_sheet.dart';
import 'ui.dart';

class PotsTab extends StatelessWidget {
  const PotsTab({super.key, required this.data});
  final AppData data;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final t = Theme.of(context).textTheme;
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
                    Text(tr('مجنّب في الصناديق', 'Set aside in pots'), style: t.titleSmall?.copyWith(color: Colors.white70)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        Fmt.money(d.potsTotal),
                        style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tr(
                        'حصالة لهدف (جوال، سفر، عمرة) أو صندوق لحاجة (علاج، طوارئ). ما تحطه فيها ينقص من رصيدك حتى تحتاجه.',
                        'A savings goal (phone, travel) or a pot for a need (medical, emergency). Money here leaves your balance until you need it.',
                      ),
                      style: t.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.inventory_2_rounded, size: 46, color: Colors.white54),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (d.pots.isEmpty)
          EmptyState(
            icon: Icons.medical_services_rounded,
            title: tr('ابدأ بحصالة أو صندوق', 'Start a savings goal or pot'),
            subtitle: tr(
              'حدّد هدفًا ومبلغًا تجمعه، أو صندوقًا للعلاج أو الطوارئ، وحط فيه كل شهر.',
              'A pot for medical bills, emergencies or travel. Add to it every month.',
            ),
          ),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.15,
          children: [
            for (final p in d.pots) _PotCard(data: d, pot: p),
            _AddCard(onTap: () => showNewPotSheet(context, d)),
          ],
        ),
      ],
    );
  }
}

class _PotCard extends StatelessWidget {
  const _PotCard({required this.data, required this.pot});
  final AppData data;
  final Pot pot;

  @override
  Widget build(BuildContext context) {
    final bal = data.potBalance(pot);
    final c = pot.colorValue;
    return Material(
      color: Brand.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.withValues(alpha: .35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PotPage(data: data, pot: pot),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ColorBadge(icon: pot.iconData, color: c, size: 40),
              const Spacer(),
              Text(
                pot.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  Fmt.money(bal),
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: vivid(c)),
                ),
              ),
              if (pot.target > 0) ...[
                const SizedBox(height: 6),
                GoalProgress(done: bal, target: pot.target, color: c, compact: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCard extends StatelessWidget {
  const _AddCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Brand.mintSoft,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: Brand.line),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_circle_rounded, color: Brand.green, size: 34),
          const SizedBox(height: 6),
          Text(
            tr('صندوق جديد', 'New pot'),
            style: TextStyle(fontWeight: FontWeight.w700, color: Brand.onMint),
          ),
        ],
      ),
    ),
  );
}

Future<void> showNewPotSheet(BuildContext context, AppData d, {Pot? edit}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PotSheet(data: d, edit: edit),
  );
}

class _PotSheet extends StatefulWidget {
  const _PotSheet({required this.data, this.edit});
  final AppData data;
  final Pot? edit;

  @override
  State<_PotSheet> createState() => _PotSheetState();
}

class _PotSheetState extends State<_PotSheet> {
  late final _name = TextEditingController(text: widget.edit?.name ?? '');
  late final _target = TextEditingController(text: (widget.edit?.target ?? 0) > 0 ? Fmt.number(widget.edit!.target) : '');
  late int _icon = widget.edit?.icon ?? 12;
  late int _color = widget.edit?.color ?? 4;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.edit == null ? tr('صندوق جديد', 'New pot') : tr('تعديل الصندوق', 'Edit pot'), style: t.titleLarge),
            if (widget.edit == null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (ar, en, i, c) in potPresets)
                    ActionChip(
                      avatar: Icon(iconAt(i), size: 18, color: colorAt(c)),
                      label: Text(tr(ar, en)),
                      onPressed: () => setState(() {
                        _name.text = tr(ar, en);
                        _icon = i;
                        _color = c;
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: tr('اسم الصندوق', 'Pot name')),
            ),
            const SizedBox(height: 10),
            AmountField(controller: _target, label: tr('الهدف (اختياري)', 'Target (optional)')),
            const SizedBox(height: 14),
            Text(tr('اللون', 'Colour'), style: t.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < colorChoices.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _color = i),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: colorChoices[i],
                      child: _color == i ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(tr('الأيقونة', 'Icon'), style: t.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 0; i < iconChoices.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _icon = i),
                    child: ColorBadge(icon: iconChoices[i], color: _icon == i ? colorAt(_color) : Brand.inkSoft, size: 40),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: colorAt(_color)),
              onPressed: () async {
                final name = _name.text.trim();
                if (name.isEmpty) {
                  showSnack(context, tr('اكتب اسم الصندوق', 'Enter a name'));
                  return;
                }
                final target = Fmt.parse(_target.text) ?? 0;
                final e = widget.edit;
                if (e == null) {
                  widget.data.pots.add(Pot(name: name, icon: _icon, color: _color, target: target));
                } else {
                  e
                    ..name = name
                    ..icon = _icon
                    ..color = _color
                    ..target = target;
                }
                await widget.data.save();
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(tr('حفظ', 'Save')),
            ),
          ],
        ),
      ),
    );
  }
}

class PotPage extends StatelessWidget {
  const PotPage({super.key, required this.data, required this.pot});
  final AppData data;
  final Pot pot;

  Future<void> _move(BuildContext context, bool deposit) async {
    final c = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              deposit
                  ? tr('حط في ${pot.name}', 'Add to ${pot.name}')
                  : tr('رجّع من ${pot.name} لرصيدك', 'Move from ${pot.name} to your balance'),
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              deposit
                  ? tr('رصيدك المتاح ${Fmt.money(data.balance)}', 'Your balance is ${Fmt.money(data.balance)}')
                  : tr('في الصندوق ${Fmt.money(data.potBalance(pot))}', 'In the pot: ${Fmt.money(data.potBalance(pot))}'),
              style: TextStyle(color: Brand.inkSoft),
            ),
            const SizedBox(height: 12),
            AmountField(controller: c, autofocus: true),
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: pot.colorValue),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('تم', 'Done')),
            ),
          ],
        ),
      ),
    );
    final v = Fmt.parse(c.text) ?? 0;
    if (ok != true || v <= 0) return;
    final before = pot.target > 0 ? data.potBalance(pot) / pot.target : 0.0;
    await data.movePot(pot, deposit ? v : -v);
    if (!deposit || pot.target <= 0 || !context.mounted) return;
    final after = data.potBalance(pot) / pot.target;
    if (before < 1 && after >= 1) {
      await celebrate(
        context,
        tr('مبروك! اكتملت ${pot.name}', 'Congrats! ${pot.name} is complete'),
        tr('جمعت ${Fmt.money(pot.target)} كاملة. هدفك صار بين يديك.', 'You saved the full ${Fmt.money(pot.target)}. Your goal is within reach.'),
      );
    } else if (before < .5 && after >= .5) {
      await celebrate(
        context,
        tr('تجاوزت النصف!', 'Past halfway!'),
        tr('أنت في ${(after * 100).floor()}% من ${pot.name}. باقي ${Fmt.money(pot.target - data.potBalance(pot))}.', 'You are at ${(after * 100).floor()}% of ${pot.name}. ${Fmt.money(pot.target - data.potBalance(pot))} to go.'),
      );
    } else {
      showSnack(context, tr('أحسنت! حطيت ${Fmt.money(v)} في ${pot.name}.', 'Nice! ${Fmt.money(v)} added to ${pot.name}.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final t = Theme.of(context).textTheme;
        final bal = data.potBalance(pot);
        final history = <(DateTime, String, double, VoidCallback)>[
          for (final m in pot.moves)
            (
              m.date,
              m.amount >= 0 ? tr('إيداع من رصيدك', 'Added from balance') : tr('رجّعته لرصيدك', 'Moved to balance'),
              m.amount,
              () async {
                final ok = await confirmDialog(
                  context,
                  title: tr('حذف هذا من السجل؟', 'Remove this from the history?'),
                  message: tr('يرجع المبلغ كما كان قبله.', 'The amount goes back to how it was before.'),
                  destructive: true,
                  confirmText: tr('حذف', 'Delete'),
                );
                if (!ok) return;
                pot.moves.remove(m);
                await data.save();
              },
            ),
          for (final x in data.txns.where((x) => x.potId == pot.id))
            (
              x.date,
              '${data.category(x.categoryId).name}${x.note.isEmpty ? '' : ' · ${x.note}'}',
              -x.amount,
              () => showTxnSheet(context, data, edit: x),
            ),
        ]..sort((a, b) => b.$1.compareTo(a.$1));
        return Scaffold(
          appBar: GradientAppBarFrame(
            child: AppBar(
              title: Text(pot.name),
              actions: [
                IconButton(
                  tooltip: tr('تعديل', 'Edit'),
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => showNewPotSheet(context, data, edit: pot),
                ),
                IconButton(
                  tooltip: tr('حذف', 'Delete'),
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: tr('حذف صندوق ${pot.name}؟', 'Delete ${pot.name}?'),
                      message: tr('ما فيه من مال يرجع لرصيدك.', 'Any money in it goes back to your balance.'),
                      destructive: true,
                      confirmText: tr('حذف', 'Delete'),
                    );
                    if (!ok) return;
                    await data.removePot(pot);
                    if (context.mounted) Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              HeroCard(
                color: pot.colorValue,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('في الصندوق', 'In this pot'), style: t.titleSmall?.copyWith(color: Colors.white70)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              Fmt.money(bal),
                              style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (pot.target > 0)
                            Text(
                              tr('من هدف ${Fmt.money(pot.target)}', 'of ${Fmt.money(pot.target)} target'),
                              style: t.bodyMedium?.copyWith(color: Colors.white70),
                            ),
                        ],
                      ),
                    ),
                    Icon(pot.iconData, size: 48, color: Colors.white60),
                  ],
                ),
              ),
              if (pot.target > 0) ...[
                const SizedBox(height: 12),
                GoalProgress(done: bal, target: pot.target, color: pot.colorValue),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: pot.colorValue),
                      onPressed: () => _move(context, true),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(tr('إيداع', 'Add')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => showTxnSheet(context, data, potId: pot.id),
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: Text(tr('اصرف منه', 'Spend')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: bal <= 0 ? null : () => _move(context, false),
                icon: const Icon(Icons.undo_rounded),
                label: Text(tr('رجّع لرصيدي', 'Back to my balance')),
              ),
              const SizedBox(height: 20),
              SectionTitle(tr('السجل', 'History')),
              const SizedBox(height: 8),
              if (history.isEmpty)
                EmptyState(icon: Icons.history_rounded, title: tr('لا شيء في السجل بعد', 'Nothing yet'))
              else
                for (final (date, label, amount, onTap) in history)
                  Card(
                    child: ListTile(
                      onTap: onTap,
                      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(dayLabel(date, DateTime.now())),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${amount >= 0 ? '+' : '−'}${Fmt.money(amount.abs())}',
                            style: TextStyle(fontWeight: FontWeight.w800, color: amount >= 0 ? incomeColor : expenseColor),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.delete_outline_rounded, size: 20, color: Brand.inkSoft),
                        ],
                      ),
                    ),
                  ),
              if (history.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    tr('اضغط على أي سطر لحذفه أو تعديله.', 'Tap any line to delete or edit it.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Brand.inkSoft, fontSize: 12),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
