/// الاشتراكات وحساب مواعيد التجديد (من تطبيق اشتراكاتي).
library;

import 'package:app_core/app_core.dart';

enum Cycle { weekly, monthly, quarterly, yearly }

String cycleLabel(Cycle c) => switch (c) {
      Cycle.weekly => tr('أسبوعي', 'Weekly'),
      Cycle.monthly => tr('شهري', 'Monthly'),
      Cycle.quarterly => tr('كل 3 أشهر', 'Every 3 months'),
      Cycle.yearly => tr('سنوي', 'Yearly'),
    };

class Subscription {
  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.startDate,
    this.remindDaysBefore = 2,
    this.note = '',
    this.paused = false,
  });

  final String id;
  String name;
  double amount;
  Cycle cycle;

  /// تاريخ أول خصم (أو أي خصم سابق معروف)؛ نحسب منه التجديدات القادمة.
  DateTime startDate;
  int remindDaysBefore;
  String note;
  bool paused;

  /// التكلفة الشهرية المكافئة.
  double get monthly => switch (cycle) {
        Cycle.weekly => amount * 52 / 12,
        Cycle.monthly => amount,
        Cycle.quarterly => amount / 3,
        Cycle.yearly => amount / 12,
      };

  double get yearly => monthly * 12;

  /// موعد الخصم رقم n بعد تاريخ البداية (0 = البداية).
  DateTime _occurrence(int n) {
    final s = startDate;
    switch (cycle) {
      case Cycle.weekly:
        return DateTime(s.year, s.month, s.day + 7 * n);
      case Cycle.monthly:
        return _addMonths(s, n);
      case Cycle.quarterly:
        return _addMonths(s, 3 * n);
      case Cycle.yearly:
        return _addMonths(s, 12 * n);
    }
  }

  /// أقرب تجديد اليوم أو بعده.
  DateTime nextRenewal(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    var n = 0;
    // تقدير سريع ثم تصحيح، حتى لا ندور آلاف المرات على اشتراك قديم.
    final days = today.difference(DateTime(startDate.year, startDate.month, startDate.day)).inDays;
    if (days > 0) {
      n = switch (cycle) {
        Cycle.weekly => days ~/ 7,
        Cycle.monthly => days ~/ 31,
        Cycle.quarterly => days ~/ 92,
        Cycle.yearly => days ~/ 366,
      };
    }
    var d = _occurrence(n);
    while (d.isBefore(today)) {
      n++;
      d = _occurrence(n);
    }
    return d;
  }

  int daysLeft(DateTime now) {
    final n = nextRenewal(now);
    return DateTime.utc(n.year, n.month, n.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
  }

  /// يضيف أشهرًا مع قصّ اليوم لآخر الشهر (31 يناير + شهر = 28/29 فبراير).
  static DateTime _addMonths(DateTime d, int months) {
    final first = DateTime(d.year, d.month + months, 1);
    final last = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, d.day > last ? last : d.day);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'cycle': cycle.name,
        'start': startDate.toIso8601String(),
        'remind': remindDaysBefore,
        'note': note,
        'paused': paused,
      };

  static Subscription fromJson(Map<String, dynamic> j) => Subscription(
        id: j['id'].toString(),
        name: j['name']?.toString() ?? '',
        amount: (j['amount'] as num?)?.toDouble() ?? 0,
        cycle: Cycle.values.byName(j['cycle'] as String),
        startDate: DateTime.parse(j['start'] as String),
        remindDaysBefore: (j['remind'] as num?)?.toInt() ?? 2,
        note: j['note']?.toString() ?? '',
        paused: j['paused'] == true,
      );
}

class Totals {
  Totals(this.monthly, this.yearly, this.activeCount);
  final double monthly;
  final double yearly;
  final int activeCount;

  static Totals of(Iterable<Subscription> subs) {
    final active = subs.where((s) => !s.paused).toList();
    final m = active.fold<double>(0, (a, s) => a + s.monthly);
    return Totals(m, m * 12, active.length);
  }
}

/// أسماء خدمات شائعة في الخليج للاختيار السريع (بدون أسعار لأنها تتغير).
const servicePresets = <String>[
  'Netflix',
  'Shahid VIP',
  'stc tv',
  'OSN+',
  'StarzPlay',
  'Amazon Prime',
  'YouTube Premium',
  'Spotify',
  'Anghami',
  'Apple Music',
  'iCloud+',
  'Google One',
  'ChatGPT Plus',

];
