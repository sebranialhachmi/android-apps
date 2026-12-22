/// صيانة السيارة: بنود بموعد (تاريخ) أو مسافة (كم) أو الاثنين، مع سجل.
library;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

enum ItemKind { oil, tyres, inspection, registration, insurance, battery, brakes, custom }

class KindInfo {
  const KindInfo(this.title, this.icon, {this.months, this.km, this.expiry = false});
  final String title;
  final IconData icon;
  final int? months;
  final int? km;

  /// بند له تاريخ انتهاء فقط (مثل رخصة السير والتأمين) يُكتب يدويًا.
  final bool expiry;
}

const kindInfo = <ItemKind, KindInfo>{
  ItemKind.oil: KindInfo('تغيير الزيت', Icons.oil_barrel_outlined, months: 6, km: 5000),
  ItemKind.tyres: KindInfo('الإطارات', Icons.tire_repair, months: 48, km: 40000),
  ItemKind.inspection: KindInfo('الفحص التقني', Icons.fact_check_outlined, expiry: true),
  ItemKind.registration: KindInfo('رخصة السير (البطاقة الرمادية)', Icons.badge_outlined, expiry: true),
  ItemKind.insurance: KindInfo('التأمين', Icons.verified_user_outlined, expiry: true),
  ItemKind.battery: KindInfo('البطارية', Icons.battery_charging_full, months: 24),
  ItemKind.brakes: KindInfo('الفرامل', Icons.do_not_step, km: 30000),
  ItemKind.custom: KindInfo('بند آخر', Icons.build_outlined),
};

enum Status { overdue, soon, ok, unknown }

class MaintItem {
  MaintItem({
    String? id,
    required this.kind,
    String? title,
    this.dueDate,
    this.dueKm,
    this.everyMonths,
    this.everyKm,
    this.remindDays = 7,
  })  : id = id ?? newId(),
        title = title ?? kindInfo[kind]!.title;

  final String id;
  ItemKind kind;
  String title;
  DateTime? dueDate;
  int? dueKm;
  int? everyMonths;
  int? everyKm;
  int remindDays;

  factory MaintItem.preset(ItemKind k) {
    final i = kindInfo[k]!;
    return MaintItem(kind: k, everyMonths: i.months, everyKm: i.km);
  }

  int? daysLeft(DateTime now) => dueDate == null
      ? null
      : DateTime(dueDate!.year, dueDate!.month, dueDate!.day)
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;

  int? kmLeft(int currentKm) => dueKm == null ? null : dueKm! - currentKm;

  Status status(DateTime now, int currentKm) {
    final d = daysLeft(now);
    final k = kmLeft(currentKm);
    if (d == null && k == null) return Status.unknown;
    if ((d != null && d < 0) || (k != null && k < 0)) return Status.overdue;
    if ((d != null && d <= 30) || (k != null && k <= 500)) return Status.soon;
    return Status.ok;
  }

  /// تسجيل أن البند أُنجز الآن، وحساب الموعد التالي من الفترة.
  void markDone(DateTime when, int km) {
    if (everyMonths != null) {
      dueDate = DateTime(when.year, when.month + everyMonths!, when.day);
    } else if (!kindInfo[kind]!.expiry) {
      dueDate = null;
    }
    if (everyKm != null) dueKm = km + everyKm!;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'k': kind.name,
        't': title,
        'dd': dueDate?.toIso8601String(),
        'dk': dueKm,
        'em': everyMonths,
        'ek': everyKm,
        'rd': remindDays,
      };

  factory MaintItem.fromJson(Map<String, dynamic> j) => MaintItem(
        id: j['id'] as String?,
        kind: ItemKind.values.firstWhere((k) => k.name == j['k'], orElse: () => ItemKind.custom),
        title: j['t'] as String?,
        dueDate: DateTime.tryParse(j['dd'] as String? ?? ''),
        dueKm: j['dk'] as int?,
        everyMonths: j['em'] as int?,
        everyKm: j['ek'] as int?,
        remindDays: j['rd'] as int? ?? 7,
      );
}

class LogEntry {
  LogEntry(this.date, this.km, this.title, [this.cost]);
  final DateTime date;
  final int km;
  final String title;
  final double? cost;

  Map<String, dynamic> toJson() => {'d': date.toIso8601String(), 'k': km, 't': title, 'c': cost};
  factory LogEntry.fromJson(Map<String, dynamic> j) => LogEntry(
        DateTime.parse(j['d'] as String),
        j['k'] as int? ?? 0,
        j['t'] as String? ?? '',
        (j['c'] as num?)?.toDouble(),
      );
}

class Car {
  Car({String? id, required this.name, this.km = 0, List<MaintItem>? items, List<LogEntry>? log})
      : id = id ?? newId(),
        items = items ?? defaultItems(),
        log = log ?? [];

  final String id;
  String name;
  int km;
  final List<MaintItem> items;
  final List<LogEntry> log;

  static List<MaintItem> defaultItems() => [
        for (final k in [ItemKind.oil, ItemKind.inspection, ItemKind.registration, ItemKind.insurance, ItemKind.tyres])
          MaintItem.preset(k),
      ];

  /// البنود مرتبة: المتأخر ثم القريب ثم غير المحدد ثم البعيد.
  List<MaintItem> sorted(DateTime now) {
    int rank(MaintItem i) => switch (i.status(now, km)) {
          Status.overdue => 0,
          Status.soon => 1,
          Status.unknown => 2,
          Status.ok => 3,
        };
    return [...items]..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        if (r != 0) return r;
        return (a.daysLeft(now) ?? 99999).compareTo(b.daysLeft(now) ?? 99999);
      });
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        'km': km,
        'i': [for (final i in items) i.toJson()],
        'l': [for (final l in log) l.toJson()],
      };

  factory Car.fromJson(Map<String, dynamic> j) => Car(
        id: j['id'] as String?,
        name: j['n'] as String? ?? '',
        km: j['km'] as int? ?? 0,
        items: [for (final i in (j['i'] as List? ?? [])) MaintItem.fromJson((i as Map).cast<String, dynamic>())],
        log: [for (final l in (j['l'] as List? ?? [])) LogEntry.fromJson((l as Map).cast<String, dynamic>())],
      );
}
