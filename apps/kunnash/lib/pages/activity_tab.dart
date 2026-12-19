import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import 'txn_sheet.dart';
import 'ui.dart';

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key, required this.data});
  final AppData data;

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  String? _cat;

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final t = Theme.of(context).textTheme;
    final all = d.txnsIn(_month);
    final list = _cat == null ? all : all.where((x) => x.categoryId == _cat).toList();
    final usedCats = {for (final x in all) x.categoryId}.map(d.category).toList();
    final income = d.incomeIn(_month), spent = d.spentIn(_month);
    final now = DateTime.now();
    String? lastDay;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        MonthSwitcher(
          month: _month,
          onChanged: (m) => setState(() {
            _month = m;
            _cat = null;
          }),
        ),
        Row(
          children: [
            Expanded(
              child: StatTile(icon: Icons.south_west_rounded, label: tr('الدخل', 'Income'), value: Fmt.money(income)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(icon: Icons.north_east_rounded, label: tr('المصروف', 'Spent'), value: Fmt.money(spent)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(icon: Icons.account_balance_wallet_rounded, label: tr('الفرق', 'Net'), value: Fmt.money(income - spent)),
            ),
          ],
        ),
        if (usedCats.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(label: Text(tr('الكل', 'All')), selected: _cat == null, onSelected: (_) => setState(() => _cat = null)),
                ),
                for (final c in usedCats)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      avatar: Icon(c.iconData, size: 16, color: _cat == c.id ? Colors.white : c.colorValue),
                      label: Text(c.name),
                      selected: _cat == c.id,
                      selectedColor: c.colorValue,
                      showCheckmark: false,
                      labelStyle: TextStyle(color: _cat == c.id ? Colors.white : Brand.ink),
                      onSelected: (_) => setState(() => _cat = c.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        if (list.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_rounded,
            title: tr('لا شيء مسجّل في ${monthName(_month)}', 'Nothing in ${monthName(_month)}'),
            subtitle: tr('اضغط + لتسجيل مصروف أو دخل.', 'Tap + to add an expense or income.'),
          )
        else
          for (final x in list) ...[
            if (dayLabel(x.date, now) != lastDay) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                child: Text(lastDay = dayLabel(x.date, now), style: t.labelLarge?.copyWith(color: Brand.inkSoft)),
              ),
            ],
            TxnTile(
              txn: x,
              category: d.category(x.categoryId),
              potName: x.potId == null ? null : d.pots.where((p) => p.id == x.potId).firstOrNull?.name,
              onTap: () => showTxnSheet(context, d, edit: x),
            ),
          ],
      ],
    );
  }
}
