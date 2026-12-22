/// بيانات كنّاش: الفئات والحركات والصناديق والملف الشخصي.
library;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import 'catalog.dart';

DateTime _d(Object? v) => DateTime.tryParse(v?.toString() ?? '') ?? DateTime.now();
double _n(Object? v) => (v as num?)?.toDouble() ?? 0;

class TxnCategory {
  TxnCategory({required this.id, required this.nameAr, required this.nameEn, required this.icon, required this.color, required this.type});

  final String id;
  String nameAr;
  String nameEn;
  int icon;
  int color;
  TxnType type;

  String get name => tr(nameAr, nameEn);
  IconData get iconData => iconAt(icon);
  Color get colorValue => colorAt(color);

  Map<String, dynamic> toJson() => {'id': id, 'ar': nameAr, 'en': nameEn, 'i': icon, 'c': color, 't': type.name};
  factory TxnCategory.fromJson(Map<String, dynamic> j) => TxnCategory(
    id: j['id'] as String,
    nameAr: j['ar'] as String? ?? '',
    nameEn: j['en'] as String? ?? '',
    icon: (j['i'] as num?)?.toInt() ?? 9,
    color: (j['c'] as num?)?.toInt() ?? 9,
    type: TxnType.values.asNameMap()[j['t']] ?? TxnType.expense,
  );

  static List<TxnCategory> defaults() => [
    for (final (id, ar, en, i, c, t) in defaultCategories) TxnCategory(id: id, nameAr: ar, nameEn: en, icon: i, color: c, type: t),
  ];
}

/// حركة مالية: مصروف أو دخل. المصروف من صندوق لا ينقص من الرصيد بل من الصندوق.
class Txn {
  Txn({String? id, required this.type, required this.amount, required this.categoryId, this.note = '', DateTime? date, this.potId})
    : id = id ?? newId(),
      date = date ?? DateTime.now();

  final String id;
  TxnType type;
  double amount;
  String categoryId;
  String note;
  DateTime date;
  String? potId;

  Map<String, dynamic> toJson() => {
    'id': id,
    't': type.name,
    'a': amount,
    'c': categoryId,
    'n': note,
    'd': date.toIso8601String(),
    'p': potId,
  };
  factory Txn.fromJson(Map<String, dynamic> j) => Txn(
    id: j['id'] as String?,
    type: TxnType.values.asNameMap()[j['t']] ?? TxnType.expense,
    amount: _n(j['a']),
    categoryId: j['c'] as String? ?? 'other',
    note: j['n'] as String? ?? '',
    date: _d(j['d']),
    potId: j['p'] as String?,
  );
}

/// تحويل بين الرصيد والصندوق: موجب = وضعت في الصندوق، سالب = سحبت منه إلى رصيدك.
class PotMove {
  PotMove({required this.amount, DateTime? date, this.note = ''}) : date = date ?? DateTime.now();
  final double amount;
  final DateTime date;
  final String note;

  Map<String, dynamic> toJson() => {'a': amount, 'd': date.toIso8601String(), 'n': note};
  factory PotMove.fromJson(Map<String, dynamic> j) => PotMove(amount: _n(j['a']), date: _d(j['d']), note: j['n'] as String? ?? '');
}

/// صندوق احتياجات: مبلغ تجنّبه لغرض (علاج، طوارئ، سفر...).
class Pot {
  Pot({String? id, required this.name, required this.icon, required this.color, this.target = 0, List<PotMove>? moves})
    : id = id ?? newId(),
      moves = moves ?? [];

  final String id;
  String name;
  int icon;
  int color;
  double target;
  final List<PotMove> moves;

  IconData get iconData => iconAt(icon);
  Color get colorValue => colorAt(color);
  double get deposited => moves.fold(0.0, (a, m) => a + m.amount);

  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'i': icon, 'c': color, 'g': target, 'm': moves.map((e) => e.toJson()).toList()};
  factory Pot.fromJson(Map<String, dynamic> j) => Pot(
    id: j['id'] as String?,
    name: j['n'] as String? ?? '',
    icon: (j['i'] as num?)?.toInt() ?? 17,
    color: (j['c'] as num?)?.toInt() ?? 10,
    target: _n(j['g']),
    moves: [for (final m in (j['m'] as List? ?? const [])) PotMove.fromJson(Map<String, dynamic>.from(m as Map))],
  );
}

class Profile {
  Profile({
    this.name = '',
    String? currency,
    this.language = 'ar',
    this.photo,
    this.income = 0,
    this.payday = 1,
    this.autoSalary = false,
    this.lastSalary,
  }) : currency = currency ?? CorePrefs.guessCurrency();

  String name;
  String currency;

  /// مسار الصورة الشخصية على الهاتف (لا تُرفع إلى الحساب).
  String? photo;
  String language;

  /// الراتب أو الدخل الشهري المعتاد.
  double income;

  /// يوم نزول الراتب في الشهر (1-28).
  int payday;

  /// يضيف الراتب تلقائيًا كل شهر في يومه.
  bool autoSalary;

  /// آخر شهر أُضيف فيه الراتب تلقائيًا (yyyy-mm).
  String? lastSalary;

  Map<String, dynamic> toJson() => {
    'name': name,
    'cur': currency,
    'lang': language,
    'inc': income,
    'pay': payday,
    'auto': autoSalary,
    'last': lastSalary,
    'photo': photo,
  };
  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    name: j['name'] as String? ?? '',
    currency: j['cur'] as String?,
    language: j['lang'] as String? ?? 'ar',
    income: _n(j['inc']),
    payday: ((j['pay'] as num?)?.toInt() ?? 1).clamp(1, 28),
    autoSalary: j['auto'] == true,
    lastSalary: j['last'] as String?,
    photo: j['photo'] as String?,
  );
}

String monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';
