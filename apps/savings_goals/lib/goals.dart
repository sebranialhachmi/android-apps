import 'package:flutter/material.dart';

class Entry {
  Entry({required this.amount, required this.at, this.note = ''});
  final double amount;
  final DateTime at;
  final String note;

  Map<String, dynamic> toJson() => {'a': amount, 't': at.toIso8601String(), 'n': note};
  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
        amount: (j['a'] as num?)?.toDouble() ?? 0,
        at: DateTime.tryParse(j['t'] as String? ?? '') ?? DateTime.now(),
        note: j['n'] as String? ?? '',
      );
}

const goalIcons = <IconData>[
  Icons.savings_rounded,
  Icons.directions_car_rounded,
  Icons.flight_takeoff_rounded,
  Icons.home_rounded,
  Icons.favorite_rounded,
  Icons.phone_iphone_rounded,
  Icons.laptop_mac_rounded,
  Icons.school_rounded,
  Icons.mosque_rounded,
  Icons.card_giftcard_rounded,
  Icons.health_and_safety_rounded,
  Icons.beach_access_rounded,
];

class Goal {
  Goal({required this.id, required this.name, required this.target, this.deadline, this.icon = 0, List<Entry>? entries})
      : entries = entries ?? [];
  final String id;
  String name;
  double target;
  DateTime? deadline;
  int icon;
  final List<Entry> entries;

  double get saved => entries.fold(0, (s, e) => s + e.amount);
  double get remaining => (target - saved).clamp(0, double.infinity).toDouble();
  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble();
  bool get done => target > 0 && saved >= target;
  IconData get iconData => goalIcons[icon.clamp(0, goalIcons.length - 1)];

  /// الأشهر المتبقية حتى الموعد (على الأقل شهر واحد إن لم يفت الموعد).
  int? monthsLeft(DateTime now) {
    final d = deadline;
    if (d == null) return null;
    final days = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (days < 0) return 0;
    final m = (days / 30.44).ceil();
    return m < 1 ? 1 : m;
  }

  double? monthlyNeeded(DateTime now) {
    final m = monthsLeft(now);
    if (m == null || m == 0) return null;
    return remaining / m;
  }

  double? weeklyNeeded(DateTime now) {
    final d = deadline;
    if (d == null) return null;
    final days = d.difference(now).inDays;
    if (days <= 0) return null;
    final w = (days / 7).ceil();
    return remaining / (w < 1 ? 1 : w);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        't': target,
        'd': deadline?.toIso8601String(),
        'i': icon,
        'e': entries.map((e) => e.toJson()).toList(),
      };

  factory Goal.fromJson(Map<String, dynamic> j) => Goal(
        id: j['id'] as String? ?? '',
        name: j['n'] as String? ?? '',
        target: (j['t'] as num?)?.toDouble() ?? 0,
        deadline: DateTime.tryParse(j['d'] as String? ?? ''),
        icon: (j['i'] as num?)?.toInt() ?? 0,
        entries: (j['e'] as List? ?? []).whereType<Map>().map((e) => Entry.fromJson(Map<String, dynamic>.from(e))).toList(),
      );
}
