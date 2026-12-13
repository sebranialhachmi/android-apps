/// المناسبات وحساب أقرب موعد قادم لكل منها. لا يعتمد على الواجهة.
library;

import 'package:hijri/hijri_calendar.dart';

enum Repeat {
  /// مرة واحدة في تاريخ محدد.
  once,

  /// كل سنة ميلادية (مثل اليوم الوطني).
  yearly,

  /// كل سنة هجرية (رمضان، العيد).
  hijriYearly,

  /// كل شهر في يوم محدد (الراتب).
  monthly,
}

class CountdownEvent {
  CountdownEvent({
    required this.id,
    required this.title,
    required this.repeat,
    this.date,
    this.hMonth = 1,
    this.hDay = 1,
    this.dayOfMonth = 27,
    this.icon = 0,
    this.builtIn = false,
  });

  final String id;
  String title;
  Repeat repeat;

  /// للتاريخ الثابت أو السنوي الميلادي.
  DateTime? date;

  /// للمناسبات الهجرية.
  int hMonth;
  int hDay;

  /// للمناسبات الشهرية.
  int dayOfMonth;

  /// رقم الأيقونة من [eventIcons].
  int icon;
  bool builtIn;

  /// أقرب موعد قادم (اليوم نفسه يُحسب "اليوم").
  DateTime? next(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    switch (repeat) {
      case Repeat.once:
        final d = date;
        if (d == null) return null;
        return DateTime(d.year, d.month, d.day);
      case Repeat.yearly:
        final d = date;
        if (d == null) return null;
        var c = _safeDate(today.year, d.month, d.day);
        if (c.isBefore(today)) c = _safeDate(today.year + 1, d.month, d.day);
        return c;
      case Repeat.monthly:
        var c = _safeDate(today.year, today.month, dayOfMonth);
        if (c.isBefore(today)) c = _safeDate(today.year, today.month + 1, dayOfMonth);
        return c;
      case Repeat.hijriYearly:
        final h = HijriCalendar.fromDate(today);
        for (var y = h.hYear; y <= h.hYear + 2; y++) {
          final g = _hijri(y, hMonth, hDay);
          if (g != null && !g.isBefore(today)) return g;
        }
        return null;
    }
  }

  /// عدد الأيام المتبقية (0 = اليوم، سالب = مضى).
  int? daysLeft(DateTime now) {
    final n = next(now);
    if (n == null) return null;
    final today = DateTime.utc(now.year, now.month, now.day);
    return DateTime.utc(n.year, n.month, n.day).difference(today).inDays;
  }

  static DateTime _safeDate(int year, int month, int day) {
    // يضبط الشهر الزائد (13 → يناير السنة التالية) ويقصّ اليوم لآخر الشهر.
    final first = DateTime(year, month, 1);
    final last = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, day > last ? last : day);
  }

  static DateTime? _hijri(int y, int m, int d) {
    try {
      final g = HijriCalendar().hijriToGregorian(y, m, d);
      return DateTime(g.year, g.month, g.day);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'repeat': repeat.name,
        'date': date?.toIso8601String(),
        'hm': hMonth,
        'hd': hDay,
        'dom': dayOfMonth,
        'icon': icon,
        'builtIn': builtIn,
      };

  static CountdownEvent fromJson(Map<String, dynamic> j) => CountdownEvent(
        id: j['id'].toString(),
        title: j['title']?.toString() ?? '',
        repeat: Repeat.values.byName(j['repeat'] as String),
        date: DateTime.tryParse(j['date']?.toString() ?? ''),
        hMonth: (j['hm'] as num?)?.toInt() ?? 1,
        hDay: (j['hd'] as num?)?.toInt() ?? 1,
        dayOfMonth: (j['dom'] as num?)?.toInt() ?? 27,
        icon: (j['icon'] as num?)?.toInt() ?? 0,
        builtIn: j['builtIn'] == true,
      );
}

/// المناسبات الجاهزة (يختار المستخدم ما يريد منها).
List<CountdownEvent> builtInEvents() => [
      CountdownEvent(id: 'ramadan', title: 'رمضان', repeat: Repeat.hijriYearly, hMonth: 9, hDay: 1, icon: 1, builtIn: true),
      CountdownEvent(id: 'fitr', title: 'عيد الفطر', repeat: Repeat.hijriYearly, hMonth: 10, hDay: 1, icon: 2, builtIn: true),
      CountdownEvent(id: 'arafah', title: 'يوم عرفة', repeat: Repeat.hijriYearly, hMonth: 12, hDay: 9, icon: 3, builtIn: true),
      CountdownEvent(id: 'adha', title: 'عيد الأضحى', repeat: Repeat.hijriYearly, hMonth: 12, hDay: 10, icon: 2, builtIn: true),
      CountdownEvent(id: 'hijri_new_year', title: 'رأس السنة الهجرية', repeat: Repeat.hijriYearly, hMonth: 1, hDay: 1, icon: 1, builtIn: true),
      CountdownEvent(id: 'salary', title: 'الراتب', repeat: Repeat.monthly, dayOfMonth: 27, icon: 4, builtIn: true),
      CountdownEvent(id: 'national_day', title: 'اليوم الوطني السعودي', repeat: Repeat.yearly, date: DateTime(2000, 9, 23), icon: 5, builtIn: true),
      CountdownEvent(id: 'founding_day', title: 'يوم التأسيس', repeat: Repeat.yearly, date: DateTime(2000, 2, 22), icon: 5, builtIn: true),
    ];

/// الأيقونات المتاحة للمناسبات (رموز Material بأسماء نصية لتخزينها كرقم).
const eventIconNames = [
  'event', 'moon', 'celebration', 'mosque', 'payments', 'flag',
  'flight', 'favorite', 'school', 'cake', 'beach', 'work',
];
