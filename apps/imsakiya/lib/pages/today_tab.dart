import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';

import '../config.dart';
import '../prayer.dart';
import '../state.dart';

class TodayTab extends StatefulWidget {
  const TodayTab({super.key, required this.state, this.now});
  final AppState state;

  /// وقت ثابت للاختبارات.
  final DateTime? now;

  @override
  State<TodayTab> createState() => _TodayTabState();
}

class _TodayTabState extends State<TodayTab> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!isRunningTests) _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String hms(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = Theme.of(context).textTheme;
    final now = s.nowAtPlace(widget.now);
    final today = DateTime(now.year, now.month, now.day);
    final times = s.timesFor(today);
    final rDay = s.ramadanDay(today);
    final beforeRamadan = today.isBefore(s.ramadanStart);
    final afterRamadan = !beforeRamadan && rDay == 0;

    // الحدث القادم: الإمساك أو الإفطار.
    late String label;
    late DateTime target;
    double? progress;
    if (now.isBefore(times.imsak)) {
      label = rDay > 0 ? 'باقي على الإمساك' : 'باقي على الفجر';
      target = rDay > 0 ? times.imsak : times.fajr;
    } else if (now.isBefore(times.maghrib)) {
      label = rDay > 0 ? 'باقي على الإفطار' : 'باقي على المغرب';
      target = times.maghrib;
      if (rDay > 0) {
        final total = times.maghrib.difference(times.imsak).inSeconds;
        progress = (now.difference(times.imsak).inSeconds / total).clamp(0.0, 1.0);
      }
    } else {
      final tomorrow = s.timesFor(today.add(const Duration(days: 1)));
      final rTomorrow = s.ramadanDay(tomorrow.date);
      label = rTomorrow > 0 ? 'باقي على إمساك الغد' : 'باقي على فجر الغد';
      target = rTomorrow > 0 ? tomorrow.imsak : tomorrow.fajr;
    }
    final left = target.difference(now);

    HijriCalendar.setLocal('ar');
    final h = HijriCalendar.fromDate(today);
    final daysToRamadan = s.ramadanStart.difference(today).inDays;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        FadeSlideIn(
          child: HeroCard(
            color: const Color(0xFF263B9E),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 18),
                    const SizedBox(width: 4),
                    Expanded(child: Text(s.place!.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                    Text('${h.hDay} ${h.longMonthName} ${h.hYear} هـ', style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 14),
                if (rDay > 0)
                  Text('اليوم $rDay من رمضان', textAlign: TextAlign.center, style: t.titleMedium?.copyWith(color: lanternGold, fontWeight: FontWeight.w800))
                else if (beforeRamadan)
                  Text(daysToRamadan == 1 ? 'رمضان يبدأ غدًا بإذن الله' : 'باقي $daysToRamadan يومًا على رمضان',
                      textAlign: TextAlign.center, style: t.titleMedium?.copyWith(color: lanternGold, fontWeight: FontWeight.w800))
                else if (afterRamadan)
                  Text('تقبّل الله صيامكم، وعيد مبارك', textAlign: TextAlign.center, style: t.titleMedium?.copyWith(color: lanternGold, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 4),
                Text(hms(left.isNegative ? Duration.zero : left),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                Text('الساعة ${s.clock(target)}', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: .85))),
                if (progress != null) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: Colors.white24, color: lanternGold),
                  ),
                  const SizedBox(height: 6),
                  Text('مضى ${(progress * 100).round()}% من صيام اليوم', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _BigTime(icon: Icons.dark_mode_rounded, label: 'الإمساك', value: s.clock(times.imsak))),
            const SizedBox(width: 12),
            Expanded(child: _BigTime(icon: Icons.wb_twilight_rounded, label: 'الإفطار', value: s.clock(times.maghrib))),
          ],
        ),
        const SizedBox(height: 16),
        SectionTitle('أوقات اليوم · ${dateAr(today)}'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [for (final p in times.all) _TimeRow(name: p.$2, value: s.clock(p.$3), next: _isNext(times, p.$3, now))]),
          ),
        ),
        const SizedBox(height: 8),
        Text('طريقة الحساب: ${s.method.ar}', textAlign: TextAlign.center, style: t.bodySmall),
      ],
    );
  }

  bool _isNext(DayTimes d, DateTime at, DateTime now) {
    for (final p in d.all) {
      if (p.$3.isAfter(now)) return p.$3 == at;
    }
    return false;
  }
}

class _BigTime extends StatelessWidget {
  const _BigTime({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            IconBadge(icon),
            const SizedBox(height: 8),
            Text(label, style: t.bodyMedium),
            Text(value, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.name, required this.value, required this.next});
  final String name;
  final String value;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = (next ? t.titleMedium?.copyWith(color: Brand.green, fontWeight: FontWeight.w800) : t.bodyLarge);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: next ? Brand.mintSoft : null, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(child: Text(name, style: style)),
          if (next) Padding(padding: const EdgeInsets.only(left: 8), child: Text('التالي', style: t.labelSmall?.copyWith(color: Brand.green))),
          Text(value, style: style),
        ],
      ),
    );
  }
}
