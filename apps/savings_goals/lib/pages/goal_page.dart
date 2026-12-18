import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../goals.dart';
import 'goal_sheet.dart';
import 'home_page.dart';

class GoalPage extends StatefulWidget {
  const GoalPage({super.key, required this.goal, required this.onChanged, required this.onDelete});
  final Goal goal;
  final Future<void> Function() onChanged;
  final Future<void> Function() onDelete;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  Goal get g => widget.goal;

  Future<void> _entry({required bool deposit}) async {
    final amount = TextEditingController();
    final note = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(c).bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(deposit ? 'إيداع في الحصّالة' : 'سحب من الحصّالة', style: Theme.of(c).textTheme.titleLarge),
          const SizedBox(height: 14),
          TextField(
            controller: amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: Theme.of(c).textTheme.headlineSmall,
            decoration: const InputDecoration(labelText: 'المبلغ', suffixText: 'ر.س'),
          ),
          const SizedBox(height: 10),
          TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)')),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
        ]),
      ),
    );
    final v = Fmt.parse(amount.text) ?? 0;
    if (ok != true || v <= 0) return;
    final wasDone = g.done;
    setState(() => g.entries.insert(0, Entry(amount: deposit ? v : -v, at: DateTime.now(), note: note.text.trim())));
    await widget.onChanged();
    if (!wasDone && g.done && mounted) {
      showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          icon: const Icon(Icons.celebration_rounded, color: Brand.gold, size: 48),
          title: const Text('مبروك! حققت هدفك', textAlign: TextAlign.center),
          content: Text('جمعت ${Fmt.money(g.saved)} لهدف "${g.name}".', textAlign: TextAlign.center),
          actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('الحمد لله'))],
          actionsAlignment: MainAxisAlignment.center,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final now = DateTime.now();
    final monthly = g.monthlyNeeded(now);
    final weekly = g.weeklyNeeded(now);
    return AdScaffold(
      appBar: AppBar(
        title: Text(g.name),
        actions: [
          IconButton(
            tooltip: 'تعديل',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              if (await showGoalSheet(context, initial: g) != null) {
                setState(() {});
                await widget.onChanged();
              }
            },
          ),
          IconButton(
            tooltip: 'حذف',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              if (await confirmDialog(context, title: 'حذف الهدف؟', message: 'يُحذف الهدف وسجل الإيداعات.', destructive: true, confirmText: 'حذف')) {
                await widget.onDelete();
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 20, 16, 24), children: [
        Center(child: progressRing(g.progress, 170)),
        const SizedBox(height: 14),
        Text(Fmt.money(g.saved), textAlign: TextAlign.center, style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, color: Brand.ink)),
        Text('من ${Fmt.money(g.target)}', textAlign: TextAlign.center, style: t.bodyLarge?.copyWith(color: Brand.inkSoft)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: StatTile(icon: Icons.flag_rounded, label: 'المتبقي', value: Fmt.money(g.remaining))),
          const SizedBox(width: 10),
          Expanded(
            child: StatTile(
              icon: Icons.event_rounded,
              label: g.deadline == null ? 'بلا موعد' : 'الموعد',
              value: g.deadline == null ? '—' : Fmt.date(g.deadline!),
            ),
          ),
        ]),
        if (!g.done && monthly != null) ...[
          const SizedBox(height: 10),
          HeroCard(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Icon(Icons.insights_rounded, size: 32),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'ادّخر ${Fmt.money(monthly.ceilToDouble())} شهريًا${weekly == null ? '' : '، أو ${Fmt.money(weekly.ceilToDouble())} أسبوعيًا'}، لتصل في الموعد.',
                  style: t.titleSmall?.copyWith(color: Colors.white, height: 1.5),
                ),
              ),
            ]),
          ),
        ],
        if (!g.done && g.deadline != null && g.monthsLeft(now) == 0) ...[
          const SizedBox(height: 10),
          const Text('فات موعد الهدف. عدّله لتحسب المبلغ الشهري من جديد.', textAlign: TextAlign.center, style: TextStyle(color: Brand.inkSoft)),
        ],
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: FilledButton.icon(onPressed: () => _entry(deposit: true), icon: const Icon(Icons.add_rounded), label: const Text('إيداع')),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(onPressed: () => _entry(deposit: false), icon: const Icon(Icons.remove_rounded), label: const Text('سحب')),
          ),
        ]),
        const SizedBox(height: 20),
        SectionTitle('السجل (${g.entries.length})'),
        const SizedBox(height: 8),
        if (g.entries.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('لا توجد إيداعات بعد.', textAlign: TextAlign.center, style: TextStyle(color: Brand.inkSoft)),
          ),
        for (final e in g.entries)
          Card(
            child: ListTile(
              leading: IconBadge(e.amount >= 0 ? Icons.south_rounded : Icons.north_rounded,
                  color: e.amount >= 0 ? Brand.green : const Color(0xFFD9534F), size: 40),
              title: Text(Fmt.money(e.amount.abs()), style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text([Fmt.date(e.at), if (e.note.isNotEmpty) e.note].join(' · ')),
              trailing: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () async {
                  setState(() => g.entries.remove(e));
                  await widget.onChanged();
                },
              ),
            ),
          ),
      ]),
    );
  }
}
