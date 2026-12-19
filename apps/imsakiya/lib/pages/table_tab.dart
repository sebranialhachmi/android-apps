import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../state.dart';

class TableTab extends StatelessWidget {
  const TableTab({super.key, required this.state, this.now});
  final AppState state;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final t = Theme.of(context).textTheme;
    final table = s.ramadanTable;
    final n = s.nowAtPlace(now);
    final today = DateTime(n.year, n.month, n.day);
    final head = t.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${s.place!.name} · من ${dateAr(s.ramadanStart)}', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            ),
            FilledButton.tonalIcon(
              onPressed: () async {
                await SharePlus.instance.share(ShareParams(text: s.shareTable()));
                AdsService.instance.showInterstitialAtBreak();
              },
              icon: const Icon(Icons.share_rounded, size: 18),
              label: const Text('مشاركة'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(gradient: Brand.headerGradient, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
          child: Row(
            children: [
              SizedBox(width: 34, child: Text('اليوم', style: head, textAlign: TextAlign.center)),
              Expanded(flex: 3, child: Text('التاريخ', style: head, textAlign: TextAlign.center)),
              Expanded(flex: 2, child: Text('الإمساك', style: head, textAlign: TextAlign.center)),
              Expanded(flex: 2, child: Text('الفجر', style: head, textAlign: TextAlign.center)),
              Expanded(flex: 2, child: Text('المغرب', style: head, textAlign: TextAlign.center)),
            ],
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
          child: Column(
            children: [
              for (var i = 0; i < table.length; i++)
                _Row(
                  day: i + 1,
                  date: table[i].date,
                  imsak: s.clock(table[i].imsak),
                  fajr: s.clock(table[i].fajr),
                  maghrib: s.clock(table[i].maghrib),
                  today: table[i].date == today,
                  odd: i.isOdd,
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'اليوم الثلاثون إن اكتمل الشهر. بداية رمضان حسب تقويم أم القرى، ويمكنك تقديمها أو تأخيرها يومًا من الإعدادات حسب إعلان بلدك.',
          style: t.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.day, required this.date, required this.imsak, required this.fajr, required this.maghrib, required this.today, required this.odd});
  final int day;
  final DateTime date;
  final String imsak;
  final String fajr;
  final String maghrib;
  final bool today;
  final bool odd;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final st = (today ? t.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: Brand.greenDark) : t.bodyMedium);
    final lastTen = day > 20;
    return Container(
      color: today ? Brand.mint : (odd ? Brand.background : null),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text('$day', textAlign: TextAlign.center, style: st?.copyWith(fontWeight: FontWeight.w800, color: lastTen ? const Color(0xFFB7791F) : null)),
          ),
          Expanded(flex: 3, child: Text('${weekdaysAr[date.weekday - 1]} ${date.day}/${date.month}', textAlign: TextAlign.center, style: st)),
          Expanded(flex: 2, child: Text(imsak, textAlign: TextAlign.center, style: st)),
          Expanded(flex: 2, child: Text(fajr, textAlign: TextAlign.center, style: st)),
          Expanded(flex: 2, child: Text(maghrib, textAlign: TextAlign.center, style: st)),
        ],
      ),
    );
  }
}
