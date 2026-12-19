import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';

import '../state.dart';

class PrayersTab extends StatefulWidget {
  const PrayersTab({super.key, required this.state, this.now});
  final AppState state;
  final DateTime? now;

  @override
  State<PrayersTab> createState() => _PrayersTabState();
}

class _PrayersTabState extends State<PrayersTab> {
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
    final now = widget.now ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final list = AppState.prayersOf(s.timesFor(today));
    var next = list.where((p) => p.$1 != 'sunrise' && p.$3.isAfter(now)).firstOrNull;
    next ??= AppState.prayersOf(s.timesFor(today.add(const Duration(days: 1)))).first;
    HijriCalendar.setLocal('ar');
    final h = HijriCalendar.fromDate(today);
    final left = next.$3.difference(now);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        FadeSlideIn(
          child: HeroCard(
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
                const SizedBox(height: 16),
                Text('الصلاة القادمة: ${next.$2}', textAlign: TextAlign.center, style: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(hms(left.isNegative ? Duration.zero : left),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                Text('الساعة ${s.clock(next.$3)}', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: .85))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SectionTitle('أوقات اليوم · ${dateAr(today)}'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (final p in list)
                  _Row(
                    name: p.$2,
                    value: s.clock(p.$3),
                    next: p.$1 == next.$1 && p.$3 == next.$3,
                    alert: s.alerts.contains(p.$1),
                    canAlert: alertable.contains(p.$1),
                    onBell: () => s.update((x) => x.alerts.contains(p.$1) ? x.alerts.remove(p.$1) : x.alerts.add(p.$1)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text('طريقة الحساب: ${s.method.ar}', textAlign: TextAlign.center, style: t.bodySmall),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.name, required this.value, required this.next, required this.alert, required this.canAlert, required this.onBell});
  final String name;
  final String value;
  final bool next;
  final bool alert;
  final bool canAlert;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = next ? t.titleMedium?.copyWith(color: Brand.green, fontWeight: FontWeight.w800) : t.bodyLarge;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(color: next ? Brand.mintSoft : null, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(child: Text(name, style: style)),
          Text(value, style: style),
          SizedBox(
            width: 44,
            child: canAlert
                ? IconButton(
                    tooltip: alert ? 'إيقاف التنبيه' : 'تنبيه عند الوقت',
                    icon: Icon(alert ? Icons.notifications_active_rounded : Icons.notifications_none_rounded, color: alert ? Brand.green : Colors.black38),
                    onPressed: () async {
                      if (!alert) await Reminders.instance.requestPermission();
                      onBell();
                    },
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
