/// ما دُمج في كنّاش: قائمة المشتريات، مفكرتي، والمحفظة (بطاقات وحسابات بعملات مختلفة).
library;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

double _n(Object? v) => (v as num?)?.toDouble() ?? 0;

// ———— قائمة المشتريات ————

class ShopItem {
  ShopItem({String? id, required this.name, this.qty = 1, this.price = 0, this.done = false}) : id = id ?? newId();
  final String id;
  String name;
  double qty;

  /// سعر الوحدة، 0 = غير معروف.
  double price;
  bool done;

  double get total => qty * price;

  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'q': qty, 'p': price, 'd': done};
  factory ShopItem.fromJson(Map<String, dynamic> j) => ShopItem(
    id: j['id'] as String?,
    name: j['n'] as String? ?? '',
    qty: (j['q'] as num?)?.toDouble() ?? 1,
    price: _n(j['p']),
    done: j['d'] == true,
  );
}

/// "طماطم 2" أو "2 طماطم" أو "حليب ×3" ← (الاسم، الكمية).
(String, double) parseQuickItem(String raw) {
  const ar = '٠١٢٣٤٥٦٧٨٩';
  var s = raw.trim().replaceAll('×', ' ').replaceAll('٫', '.').replaceAll(RegExp(r'\s+'), ' ');
  for (var d = 0; d < 10; d++) {
    s = s.replaceAll(ar[d], '$d');
  }
  final end = RegExp(r'^(.*\S)\s+(\d+(?:[.,]\d+)?)$').firstMatch(s);
  if (end != null) return (end.group(1)!, Fmt.parse(end.group(2)!) ?? 1);
  final start = RegExp(r'^(\d+(?:[.,]\d+)?)\s+(.+)$').firstMatch(s);
  if (start != null) return (start.group(2)!, Fmt.parse(start.group(1)!) ?? 1);
  return (s, 1);
}

const shopSuggestions = [
  'خبز', 'حليب', 'بيض', 'رز', 'دجاج', 'لحم', 'طماطم', 'بصل', 'بطاطس', 'زيت', //
  'سكر', 'شاي', 'قهوة', 'تمر', 'جبن', 'ماء', 'مناديل', 'صابون',
];

// ———— مفكرتي ————

const noteColors = <Color>[
  Color(0xFFFFFFFF),
  Color(0xFFFFF3BF),
  Color(0xFFFFE3E3),
  Color(0xFFD3F9D8),
  Color(0xFFD0EBFF),
  Color(0xFFE5DBFF),
];

class Note {
  Note({String? id, this.title = '', this.body = '', this.color = 0, this.pinned = false, DateTime? updated})
    : id = id ?? newId(),
      updated = updated ?? DateTime.now();
  final String id;
  String title;
  String body;
  int color;
  bool pinned;
  DateTime updated;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;

  String get plain => [if (title.trim().isNotEmpty) title.trim(), if (body.trim().isNotEmpty) body.trim()].join('\n');

  Map<String, dynamic> toJson() => {'id': id, 't': title, 'b': body, 'c': color, 'p': pinned, 'u': updated.toIso8601String()};
  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id: j['id'] as String?,
    title: j['t'] as String? ?? '',
    body: j['b'] as String? ?? '',
    color: ((j['c'] as num?)?.toInt() ?? 0).clamp(0, noteColors.length - 1),
    pinned: j['p'] == true,
    updated: DateTime.tryParse(j['u']?.toString() ?? ''),
  );
}

// ———— المحفظة ————

enum AccountKind { cash, bank, card }

extension AccountKindX on AccountKind {
  String get label => switch (this) {
    AccountKind.cash => tr('نقدًا', 'Cash'),
    AccountKind.bank => tr('حساب بنكي', 'Bank account'),
    AccountKind.card => tr('بطاقة', 'Card'),
  };
  IconData get icon => switch (this) {
    AccountKind.cash => Icons.payments_rounded,
    AccountKind.bank => Icons.account_balance_rounded,
    AccountKind.card => Icons.credit_card_rounded,
  };
}

/// تغيّر في رصيد حساب: موجب = إيداع، سالب = سحب.
class AccountMove {
  AccountMove({required this.amount, DateTime? date, this.note = ''}) : date = date ?? DateTime.now();
  final double amount;
  final DateTime date;
  final String note;

  Map<String, dynamic> toJson() => {'a': amount, 'd': date.toIso8601String(), 'n': note};
  factory AccountMove.fromJson(Map<String, dynamic> j) =>
      AccountMove(amount: _n(j['a']), date: DateTime.tryParse(j['d']?.toString() ?? ''), note: j['n'] as String? ?? '');
}

/// حساب أو بطاقة في المحفظة. له عملته الخاصة، ولا يدخل في الرصيد الرئيسي.
/// لا نحفظ أرقام البطاقات أو الحسابات: الاسم والعملة والرصيد فقط.
class Account {
  Account({String? id, required this.name, this.kind = AccountKind.bank, required this.currency, this.color = 1, List<AccountMove>? moves})
    : id = id ?? newId(),
      moves = moves ?? [];
  final String id;
  String name;
  AccountKind kind;
  String currency;
  int color;
  final List<AccountMove> moves;

  double get balance => moves.fold(0.0, (a, m) => a + m.amount);

  Map<String, dynamic> toJson() => {
    'id': id,
    'n': name,
    'k': kind.name,
    'cur': currency,
    'c': color,
    'm': moves.map((e) => e.toJson()).toList(),
  };
  factory Account.fromJson(Map<String, dynamic> j) => Account(
    id: j['id'] as String?,
    name: j['n'] as String? ?? '',
    kind: AccountKind.values.asNameMap()[j['k']] ?? AccountKind.bank,
    currency: j['cur'] as String? ?? 'USD',
    color: (j['c'] as num?)?.toInt() ?? 1,
    moves: [for (final m in (j['m'] as List? ?? const [])) AccountMove.fromJson(Map<String, dynamic>.from(m as Map))],
  );
}

// ———— هدف بالأقساط ————

/// شيء تدفعه على أقساط شهرية (مثل جوال بـ10,000 تدفع منه 1,000 كل شهر).
class Installment {
  Installment({
    String? id,
    required this.name,
    required this.total,
    required this.monthly,
    this.payDay = 1,
    this.remind = true,
    List<AccountMove>? payments,
    DateTime? created,
  }) : id = id ?? newId(),
       payments = payments ?? [],
       created = created ?? DateTime.now();

  final String id;
  String name;
  double total;
  double monthly;

  /// يوم القسط في الشهر (1-28).
  int payDay;
  bool remind;
  final List<AccountMove> payments;
  final DateTime created;

  double get paid => payments.fold(0.0, (a, p) => a + p.amount);
  double get left => (total - paid).clamp(0, double.infinity).toDouble();
  double get progress => total <= 0 ? 0 : (paid / total).clamp(0, 1).toDouble();
  bool get done => total > 0 && paid >= total - 0.005;

  /// عدد الأقساط الباقية بالقسط الحالي.
  int get monthsLeft => monthly <= 0 ? 0 : (left / monthly).ceil();

  /// هل دُفع قسط هذا الشهر؟
  bool paidIn(DateTime month) => payments.any((p) => p.date.year == month.year && p.date.month == month.month);

  /// موعد القسط القادم (اليوم إن لم يُدفع قسط هذا الشهر بعد).
  DateTime? nextDue(DateTime now) {
    if (done) return null;
    return paidIn(now) ? DateTime(now.year, now.month + 1, payDay) : DateTime(now.year, now.month, payDay);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'n': name,
    't': total,
    'm': monthly,
    'd': payDay,
    'r': remind,
    'p': payments.map((e) => e.toJson()).toList(),
    'c': created.toIso8601String(),
  };
  factory Installment.fromJson(Map<String, dynamic> j) => Installment(
    id: j['id'] as String?,
    name: j['n'] as String? ?? '',
    total: _n(j['t']),
    monthly: _n(j['m']),
    payDay: ((j['d'] as num?)?.toInt() ?? 1).clamp(1, 28),
    remind: j['r'] != false,
    payments: [for (final m in (j['p'] as List? ?? const [])) AccountMove.fromJson(Map<String, dynamic>.from(m as Map))],
    created: DateTime.tryParse(j['c']?.toString() ?? ''),
  );
}
