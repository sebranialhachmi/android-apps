/// تقويم الدوام: نمط يتكرر من تاريخ بداية، مع تعديلات يدوية لأيام معينة.
library;

import 'package:flutter/material.dart';

enum ShiftType { day, evening, night, off }

extension ShiftTypeX on ShiftType {
  String get label => switch (this) {
    ShiftType.day => 'نهاري',
    ShiftType.evening => 'مسائي',
    ShiftType.night => 'ليلي',
    ShiftType.off => 'راحة',
  };
  String get letter => switch (this) {
    ShiftType.day => 'ن',
    ShiftType.evening => 'م',
    ShiftType.night => 'ل',
    ShiftType.off => 'ر',
  };
  Color get color => switch (this) {
    ShiftType.day => const Color(0xFFF59F00),
    ShiftType.evening => const Color(0xFFE8590C),
    ShiftType.night => const Color(0xFF4263EB),
    ShiftType.off => const Color(0xFF2F9E44),
  };
  IconData get icon => switch (this) {
    ShiftType.day => Icons.wb_sunny_rounded,
    ShiftType.evening => Icons.wb_twilight_rounded,
    ShiftType.night => Icons.nightlight_round,
    ShiftType.off => Icons.weekend_rounded,
  };
  bool get isWork => this != ShiftType.off;
}

ShiftType _t(String c) => switch (c) {
  'D' => ShiftType.day,
  'E' => ShiftType.evening,
  'N' => ShiftType.night,
  _ => ShiftType.off,
};

String _c(ShiftType t) => switch (t) {
  ShiftType.day => 'D',
  ShiftType.evening => 'E',
  ShiftType.night => 'N',
  ShiftType.off => 'O',
};

/// أنماط جاهزة: (الاسم، النمط).
const presets = <(String, String)>[
  ('4 أيام دوام و4 راحة', 'DDDDOOOO'),
  ('يوم دوام ويوم راحة', 'DO'),
  ('نهار، ليل، ثم يومان راحة', 'DNOO'),
  ('يومان نهار، يومان ليل، 4 راحة', 'DDNNOOOO'),
  ('صباحي ومسائي وليلي بالتناوب', 'DDEENNOO'),
  ('5 أيام دوام ويومان راحة', 'DDDDDOO'),
  ('6 أيام دوام ويوم راحة', 'DDDDDDO'),
  ('24 ساعة ثم يومان راحة', 'NOO'),
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String ymd(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class Schedule {
  Schedule({
    this.pattern = 'DDDDOOOO',
    DateTime? start,
    Map<String, String>? overrides,
    Map<String, String>? notes,
    Map<String, int>? startMinutes,
    this.remindMinutes = 60,
    this.remind = false,
    this.name = '',
  }) : start = dateOnly(start ?? DateTime.now()),
       overrides = overrides ?? {},
       notes = notes ?? {},
       startMinutes = startMinutes ?? {'D': 7 * 60, 'E': 15 * 60, 'N': 19 * 60};

  /// حرف لكل يوم في الدورة: D نهاري، E مسائي، N ليلي، O راحة.
  String pattern;

  /// يوم يقابل أول حرف في النمط.
  DateTime start;

  /// تعديلات يدوية: تاريخ ← حرف.
  final Map<String, String> overrides;

  /// ملاحظة على يوم (مثل: مبادلة مع أحمد).
  final Map<String, String> notes;

  /// بداية كل وردية بالدقائق من منتصف الليل.
  final Map<String, int> startMinutes;

  int remindMinutes;
  bool remind;
  String name;

  List<ShiftType> get cycle => [for (final ch in pattern.split('')) _t(ch)];

  ShiftType patternOn(DateTime day) {
    final p = pattern.isEmpty ? 'O' : pattern;
    final diff = dateOnly(day).difference(start).inDays;
    final i = diff % p.length;
    return _t(p[i < 0 ? i + p.length : i]);
  }

  ShiftType on(DateTime day) {
    final o = overrides[ymd(day)];
    return o != null ? _t(o) : patternOn(day);
  }

  bool isOverridden(DateTime day) => overrides.containsKey(ymd(day));

  void setOverride(DateTime day, ShiftType? t) {
    final k = ymd(day);
    if (t == null || t == patternOn(day)) {
      overrides.remove(k);
    } else {
      overrides[k] = _c(t);
    }
  }

  void setPattern(List<ShiftType> c) => pattern = c.map(_c).join();

  /// وقت بداية الوردية في ذلك اليوم، أو null ليوم الراحة.
  DateTime? startAt(DateTime day) {
    final t = on(day);
    if (!t.isWork) return null;
    final m = startMinutes[_c(t)] ?? 7 * 60;
    return DateTime(day.year, day.month, day.day).add(Duration(minutes: m));
  }

  String timeOf(ShiftType t) {
    final m = startMinutes[_c(t)];
    if (m == null || !t.isWork) return '';
    return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  }

  void setTime(ShiftType t, int minutes) => startMinutes[_c(t)] = minutes;

  /// عدد أيام كل نوع في الشهر.
  Map<ShiftType, int> monthCounts(DateTime month) {
    final out = {for (final t in ShiftType.values) t: 0};
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    for (var d = 1; d <= days; d++) {
      final t = on(DateTime(month.year, month.month, d));
      out[t] = out[t]! + 1;
    }
    return out;
  }

  /// أقرب يوم راحة من اليوم (يشمل اليوم).
  DateTime? nextOff(DateTime from) {
    for (var i = 0; i < 400; i++) {
      final d = dateOnly(from).add(Duration(days: i));
      if (!on(d).isWork) return d;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'p': pattern,
    's': ymd(start),
    'o': overrides,
    'n': notes,
    't': startMinutes,
    'rm': remindMinutes,
    'r': remind,
    'name': name,
  };

  factory Schedule.fromJson(Map<String, dynamic> j) => Schedule(
    pattern: (j['p'] as String?)?.isNotEmpty == true ? j['p'] as String : 'DDDDOOOO',
    start: DateTime.tryParse(j['s']?.toString() ?? ''),
    overrides: Map<String, String>.from(j['o'] as Map? ?? const {}),
    notes: Map<String, String>.from(j['n'] as Map? ?? const {}),
    startMinutes: (j['t'] as Map?)?.map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
    remindMinutes: (j['rm'] as num?)?.toInt() ?? 60,
    remind: j['r'] == true,
    name: j['name'] as String? ?? '',
  );
}
