import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../state.dart';

class MonthTab extends StatefulWidget {
  const MonthTab({super.key, required this.state});
  final AppState state;

  @override
  State<MonthTab> createState() => _MonthTabState();
}

class _MonthTabState extends State<MonthTab> {
  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = Theme.of(context).textTheme;
    final days = DateTime(month.year, month.month + 1, 0).day;
    final now = DateTime.now();
    final head = t.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700);
    const cols = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 24),
      children: [
        Row(
          children: [
            IconButton(icon: const Icon(Icons.chevron_right_rounded), onPressed: () => setState(() => month = DateTime(month.year, month.month - 1))),
            Expanded(child: Text('${monthsAr[month.month - 1]} ${month.year}', textAlign: TextAlign.center, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
            IconButton(icon: const Icon(Icons.chevron_left_rounded), onPressed: () => setState(() => month = DateTime(month.year, month.month + 1))),
            IconButton(
              tooltip: 'مشاركة الجدول',
              icon: const Icon(Icons.share_rounded),
              onPressed: () async {
                await SharePlus.instance.share(ShareParams(text: s.shareMonth(month)));
                AdsService.instance.showInterstitialAtBreak();
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(gradient: Brand.headerGradient, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
          child: Row(
            children: [
              SizedBox(width: 28, child: Text('اليوم', style: head, textAlign: TextAlign.center)),
              for (final c in cols) Expanded(child: Text(prayerNames[c]!, style: head, textAlign: TextAlign.center)),
            ],
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
          child: Column(
            children: [
              for (var i = 1; i <= days; i++)
                Builder(builder: (context) {
                  final date = DateTime(month.year, month.month, i);
                  final ps = AppState.prayersOf(s.timesFor(date));
                  final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
                  final st = isToday ? t.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: Brand.greenDark) : t.bodySmall;
                  return Container(
                    color: isToday ? Brand.mint : (i.isOdd ? Brand.background : null),
                    padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
                    child: Row(
                      children: [
                        SizedBox(width: 28, child: Text('$i', textAlign: TextAlign.center, style: st?.copyWith(fontWeight: FontWeight.w800))),
                        for (final p in ps)
                          Expanded(child: Text(s.clock(p.$3).replaceAll(' ص', '').replaceAll(' م', ''), textAlign: TextAlign.center, style: st)),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }
}
