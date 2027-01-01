import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/tasks.dart';
import 'subs_page.dart';
import 'tasks_tab.dart';

import '../data/app_data.dart';
import '../data/catalog.dart';
import '../data/cloud.dart';
import 'account_page.dart';
import 'extras_pages.dart';
import '../data/coach.dart';
import 'pot_pages.dart';
import 'split_pages.dart';
import 'txn_sheet.dart';
import 'ui.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.data, required this.onGoTo, this.now});
  final AppData data;
  final ValueChanged<int> onGoTo;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final t = Theme.of(context).textTheme;
    final today = now ?? DateTime.now();
    final month = DateTime(today.year, today.month);
    final income = d.incomeIn(month), spent = d.spentIn(month);
    final byCat = d.spendingByCategory(month);
    final recent = [...d.txns]..sort((a, b) => b.date.compareTo(a.date));
    final upcoming = d.subs.where((s) => !s.paused && s.daysLeft(today) <= 7).toList()
      ..sort((a, b) => a.daysLeft(today).compareTo(b.daysLeft(today)));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        HeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${greeting(d.profile.name, today)} · ${tr('رصيدك المتاح', 'Available balance')}',
                style: t.titleSmall?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  Fmt.money(d.balance),
                  style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      icon: Icons.south_west_rounded,
                      label: tr('دخل ${monthName(month)}', 'In ${monthName(month)}'),
                      value: Fmt.money(income),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(icon: Icons.north_east_rounded, label: tr('مصروف الشهر', 'Spent this month'), value: Fmt.money(spent)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: expenseColor),
                onPressed: () => showTxnSheet(context, d),
                icon: const Icon(Icons.remove_rounded),
                label: Text(tr('مصروف', 'Expense')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: incomeColor),
                onPressed: () => showTxnSheet(context, d, type: TxnType.income),
                icon: const Icon(Icons.add_rounded),
                label: Text(tr('دخل', 'Income')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        FriendlyNote(text: coachLine(d, today)),
        const SizedBox(height: 4),
        Row(
          children: [
            _Shortcut(
              icon: Icons.account_balance_wallet_rounded,
              color: const Color(0xFF4263EB),
              label: tr('المحفظة', 'Wallet'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WalletPage(data: d))),
            ),
            _Shortcut(
              icon: Icons.shopping_cart_rounded,
              color: const Color(0xFFF76707),
              label: tr('المشتريات', 'Shopping'),
              badge: d.shopping.where((i) => !i.done).length,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShoppingPage(data: d))),
            ),
            _Shortcut(
              icon: Icons.sticky_note_2_rounded,
              color: const Color(0xFFF59F00),
              label: tr('مفكرتي', 'Notes'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotesPage(data: d))),
            ),
            _Shortcut(
              icon: Icons.autorenew_rounded,
              color: const Color(0xFF4263EB),
              label: tr('اشتراكاتي', 'Subscriptions'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SubsPage(data: d))),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _TodayTasks(data: d, day: today, onOpen: () => onGoTo(2)),
        if (Cloud.instance.enabled && !Cloud.instance.signedIn && d.hasRecords) ...[
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_upload_rounded, color: Color(0xFF1C7ED6)),
              title: Text(tr('احفظ بياناتك في حساب', 'Save your data to an account'), style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(tr('سجّل بإيميلك لتبقى بياناتك إن غيّرت هاتفك', 'Sign up with your email to keep your data if you change phones')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AccountPage(data: d))),
            ),
          ),
        ],
        const SizedBox(height: 20),
        SectionTitle(tr('أين ذهب مصروفك هذا الشهر', 'Where your money went this month')),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: byCat.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      tr(
                        'لا مصاريف هذا الشهر بعد. سجّل أول مصروف وتشوف التوزيع هنا.',
                        'No spending this month yet. Add an expense to see the breakdown here.',
                      ),
                      textAlign: TextAlign.center,
                      style: t.bodyMedium?.copyWith(color: Brand.inkSoft),
                    ),
                  )
                : Row(
                    children: [
                      Donut(
                        size: 120,
                        parts: [for (final (c, v) in byCat) (c.colorValue, v)],
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tr('المصروف', 'Spent'), style: t.labelSmall?.copyWith(color: Brand.inkSoft)),
                            FittedBox(
                              child: Text(Fmt.number(spent), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            for (final (c, v) in byCat.take(5))
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(color: c.colorValue, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                                    Text('${(v / spent * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(
          tr('صناديق الاحتياجات', 'Savings pots'),
          trailing: TextButton(onPressed: () => onGoTo(3), child: Text(tr('الكل', 'All'))),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 96,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final p in d.pots)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: _PotChip(
                    color: p.colorValue,
                    icon: p.iconData,
                    name: p.name,
                    value: Fmt.money(d.potBalance(p)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PotPage(data: d, pot: p),
                      ),
                    ),
                  ),
                ),
              _PotChip(
                color: Brand.green,
                icon: Icons.add_rounded,
                name: tr('صندوق جديد', 'New pot'),
                value: tr('علاج، طوارئ…', 'Medical, emergency…'),
                onTap: () => showNewPotSheet(context, d),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onGoTo(4),
                child: StatTile(
                  icon: Icons.call_received_rounded,
                  label: tr('لك عند الناس', 'Owed to you'),
                  value: Fmt.money(d.ledger.totalToReceive),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onGoTo(4),
                child: StatTile(icon: Icons.call_made_rounded, label: tr('عليك للناس', 'You owe'), value: Fmt.money(d.ledger.totalToPay)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SplitPage(data: d))),
            leading: const ColorBadge(icon: Icons.groups_rounded, color: Color(0xFFF76707)),
            title: Text(tr('تقسيم الفاتورة', 'Split the bill'), style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(
              d.groups.isEmpty
                  ? tr('طلعة أو رحلة مع الأصحاب', 'An outing or trip with friends')
                  : tr('${d.groups.length} طلعات ورحلات', '${d.groups.length} outings and trips'),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 20),
          SectionTitle(tr('اشتراكات تتجدد قريبًا', 'Renewing soon')),
          const SizedBox(height: 8),
          for (final s in upcoming.take(3))
            Card(
              child: ListTile(
                leading: const ColorBadge(icon: Icons.autorenew_rounded, color: Color(0xFF4263EB)),
                title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  s.daysLeft(today) == 0 ? tr('اليوم', 'Today') : tr('بعد ${s.daysLeft(today)} يوم', 'In ${s.daysLeft(today)} days'),
                ),
                trailing: Text(Fmt.money(s.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
        ],
        const SizedBox(height: 20),
        SectionTitle(
          tr('آخر ما سجّلته', 'Recent entries'),
          trailing: TextButton(onPressed: () => onGoTo(1), child: Text(tr('الكل', 'All'))),
        ),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
            title: tr('لا شيء مسجّل بعد', 'Nothing yet'),
            subtitle: tr('سجّل مصروفك أو دخلك من الزرين فوق.', 'Add an expense or income with the buttons above.'),
          )
        else
          for (final x in recent.take(5))
            TxnTile(
              txn: x,
              category: d.category(x.categoryId),
              potName: x.potId == null ? null : d.pots.where((p) => p.id == x.potId).firstOrNull?.name,
              onTap: () => showTxnSheet(context, d, edit: x),
            ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PotChip extends StatelessWidget {
  const _PotChip({required this.color, required this.icon, required this.name, required this.value, required this.onTap});
  final Color color;
  final IconData icon;
  final String name;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 140,
    child: Material(
      color: color.withValues(alpha: .10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: color.withValues(alpha: .35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  style: TextStyle(fontWeight: FontWeight.w800, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.color, required this.label, required this.onTap, this.badge = 0});
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              child: ColorBadge(icon: icon, color: color, size: 48),
            ),
            const SizedBox(height: 6),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
          ],
        ),
      ),
    ),
  );
}


/// بطاقة «مهام اليوم» في الرئيسية.
class _TodayTasks extends StatelessWidget {
  const _TodayTasks({required this.data, required this.day, required this.onOpen});
  final AppData data;
  final DateTime day;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final sum = DayTasks(TaskItem.dateOnly(day), data.tasks);
    final pending = sum.items.where((t) => t.stateOn(day) == TaskState.pending).take(3).toList();
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const ColorBadge(icon: Icons.checklist_rtl_rounded, color: tasksColor, size: 36),
                  const SizedBox(width: 10),
                  Expanded(child: Text(tr('مهام اليوم', 'Today\'s tasks'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                  Text(
                    sum.total == 0 ? tr('أضف مهمة', 'Add a task') : '${sum.done}/${sum.total}',
                    style: TextStyle(fontWeight: FontWeight.w800, color: vivid(tasksColor)),
                  ),
                ],
              ),
              for (final t in pending)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 6, start: 4),
                  child: Row(
                    children: [
                      Icon(Icons.radio_button_unchecked_rounded, size: 18, color: vivid(TaskCat.of(t.category).color)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (t.remind) Text(t.timeLabel(), style: TextStyle(color: Brand.inkSoft, fontSize: 12.5)),
                    ],
                  ),
                ),
              if (sum.total > 0 && sum.pending == 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(tr('أنجزت كل مهام اليوم', 'All of today\'s tasks are done'), style: TextStyle(color: Brand.inkSoft)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
