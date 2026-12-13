/// متابعة الجمعية (القطة الشهرية): الأعضاء بترتيب الأدوار، المبلغ الشهري،
/// من دفع في كل شهر، ومن استلم. التطبيق للمتابعة فقط ولا يحوّل أموالًا.
library;

import 'dart:math' as math;

import 'package:app_core/app_core.dart';

class Jamiya {
  Jamiya({
    String? id,
    required this.name,
    required this.amount,
    required this.members,
    required this.startYear,
    required this.startMonth,
    this.payDay = 1,
    this.currency = 'ر.س',
    this.remind = true,
    Map<int, Set<int>>? paid,
    Set<int>? received,
  })  : id = id ?? newId(),
        paid = paid ?? {},
        received = received ?? {};

  final String id;
  String name;

  /// القسط الشهري لكل عضو.
  double amount;

  /// الأعضاء بترتيب الاستلام: العضو رقم k يستلم في الشهر k.
  final List<String> members;
  int startYear;
  int startMonth;

  /// يوم الاستلام في الشهر.
  int payDay;
  String currency;
  bool remind;

  /// رقم الشهر ← أرقام الأعضاء الذين دفعوا فيه.
  final Map<int, Set<int>> paid;

  /// أرقام الأشهر التي تم فيها التسليم لصاحب الدور.
  final Set<int> received;

  int get months => members.length;
  double get pot => amount * members.length;

  DateTime dateOf(int month) {
    final first = DateTime(startYear, startMonth + month, 1);
    final last = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, math.min(payDay, last));
  }

  /// الشهر الحالي (أو الأقرب) من بداية الجمعية؛ -1 قبل البداية، months بعد النهاية.
  int currentMonth(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    for (var k = 0; k < months; k++) {
      if (!dateOf(k).isBefore(today)) return k;
    }
    return months;
  }

  bool isPaid(int month, int member) => paid[month]?.contains(member) ?? false;

  void togglePaid(int month, int member) {
    final s = paid.putIfAbsent(month, () => <int>{});
    if (!s.remove(member)) s.add(member);
  }

  int paidCount(int month) => paid[month]?.length ?? 0;

  /// المبلغ المجموع في شهر معيّن (لا يشمل حصة صاحب الدور إن لم يُسجّل دفعه).
  double collected(int month) => paidCount(month) * amount;

  /// الأعضاء الذين لم يدفعوا بعد في هذا الشهر.
  List<int> unpaid(int month) => [for (var i = 0; i < months; i++) if (!isPaid(month, i)) i];

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': name,
        'a': amount,
        'm': members,
        'y': startYear,
        'mo': startMonth,
        'd': payDay,
        'c': currency,
        'r': remind,
        'p': {for (final e in paid.entries) '${e.key}': e.value.toList()},
        'rc': received.toList(),
      };

  factory Jamiya.fromJson(Map<String, dynamic> j) => Jamiya(
        id: j['id'] as String?,
        name: j['n'] as String? ?? '',
        amount: (j['a'] as num).toDouble(),
        members: (j['m'] as List).cast<String>(),
        startYear: j['y'] as int,
        startMonth: j['mo'] as int,
        payDay: j['d'] as int? ?? 1,
        currency: j['c'] as String? ?? 'ر.س',
        remind: j['r'] as bool? ?? true,
        paid: {
          for (final e in ((j['p'] as Map?) ?? {}).entries)
            int.parse(e.key as String): (e.value as List).cast<int>().toSet()
        },
        received: ((j['rc'] as List?) ?? []).cast<int>().toSet(),
      );

  String monthText(int k) {
    final d = dateOf(k);
    final b = StringBuffer('$name · الشهر ${k + 1} (${Fmt.date(d)})\n');
    b.writeln('يستلم: ${members[k]} مبلغ ${Fmt.money(pot, currency)}');
    final u = unpaid(k);
    if (u.isEmpty) {
      b.write('دفع الجميع ✔');
    } else {
      b.write('لم يُسجَّل دفع: ${u.map((i) => members[i]).join('، ')}');
    }
    return b.toString();
  }
}

const currencies = ['ر.س', 'د.إ', 'د.ك', 'ر.ق', 'د.ب', 'ر.ع', 'ج.م', 'د.أ', 'د.ج', 'د.م', 'د.ت'];
