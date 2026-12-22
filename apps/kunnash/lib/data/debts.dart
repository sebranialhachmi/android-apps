/// الديون: أشخاص وحركات (من دفتر الديون).
library;

import 'package:app_core/app_core.dart';

enum DebtKind {
  /// أعطيته (مال أو بضاعة بالدين): يزيد ما لك عنده.
  gave,

  /// أخذت منه (سداد أو سلف): يقلل ما لك أو يجعل عليك له.
  got,
}

class Person {
  Person({String? id, required this.name, this.phone = '', DateTime? createdAt})
    : id = id ?? newId(),
      createdAt = createdAt ?? DateTime.now();

  final String id;
  String name;
  String phone;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'created': createdAt.toIso8601String()};
  factory Person.fromJson(Map<String, dynamic> j) => Person(
    id: j['id'].toString(),
    name: j['name']?.toString() ?? '',
    phone: j['phone']?.toString() ?? '',
    createdAt: DateTime.tryParse(j['created']?.toString() ?? ''),
  );
}

class DebtEntry {
  DebtEntry({
    String? id,
    required this.personId,
    required this.kind,
    required this.amount,
    this.note = '',
    DateTime? date,
    this.dueDate,
    this.wallet = true,
  }) : id = id ?? newId(),
       date = date ?? DateTime.now();

  final String id;
  final String personId;
  DebtKind kind;
  double amount;
  String note;
  DateTime date;
  DateTime? dueDate;

  /// المال خرج من رصيدك أو دخل إليه (وليس بضاعة مثلًا).
  bool wallet;

  /// موجب = لك عنده، سالب = عليك له.
  double get signed => kind == DebtKind.gave ? amount : -amount;

  Map<String, dynamic> toJson() => {
    'id': id,
    'person': personId,
    'kind': kind.name,
    'amount': amount,
    'note': note,
    'date': date.toIso8601String(),
    'due': dueDate?.toIso8601String(),
    'w': wallet,
  };
  factory DebtEntry.fromJson(Map<String, dynamic> j) => DebtEntry(
    id: j['id'].toString(),
    personId: j['person'].toString(),
    kind: DebtKind.values.asNameMap()[j['kind']] ?? DebtKind.gave,
    amount: (j['amount'] as num).toDouble(),
    note: j['note']?.toString() ?? '',
    date: DateTime.tryParse(j['date']?.toString() ?? ''),
    dueDate: DateTime.tryParse(j['due']?.toString() ?? ''),
    wallet: j['w'] != false,
  );
}

class Ledger {
  Ledger({List<Person>? people, List<DebtEntry>? entries}) : people = people ?? [], entries = entries ?? [];

  final List<Person> people;
  final List<DebtEntry> entries;

  List<DebtEntry> entriesOf(String personId) =>
      entries.where((e) => e.personId == personId).toList()..sort((a, b) => b.date.compareTo(a.date));

  double balanceOf(String personId) => entries.where((e) => e.personId == personId).fold(0.0, (sum, e) => sum + e.signed);

  double get totalToReceive => people.map((p) => balanceOf(p.id)).where((b) => b > 0).fold(0.0, (a, b) => a + b);

  double get totalToPay => people.map((p) => balanceOf(p.id)).where((b) => b < 0).fold(0.0, (a, b) => a - b);

  /// أثر الديون على رصيدك: ما أعطيته من رصيدك ينقصه، وما استلمته يزيده.
  double get walletEffect => entries.where((e) => e.wallet).fold(0.0, (a, e) => a - e.signed);

  void removePerson(String id) {
    people.removeWhere((p) => p.id == id);
    entries.removeWhere((e) => e.personId == id);
  }

  DateTime lastActivity(Person p) {
    final es = entries.where((e) => e.personId == p.id);
    if (es.isEmpty) return p.createdAt;
    return es.map((e) => e.date).reduce((a, b) => a.isAfter(b) ? a : b);
  }
}

/// مفتاح الدولة حسب عملة المستخدم، للأرقام المحلية التي تبدأ بـ 0.
const dialCodeByCurrency = {
  'DZD': '213', 'MAD': '212', 'TND': '216', 'LYD': '218', 'EGP': '20', 'SDG': '249', //
  'SAR': '966', 'AED': '971', 'KWD': '965', 'QAR': '974', 'BHD': '973', 'OMR': '968',
  'JOD': '962', 'IQD': '964', 'SYP': '963', 'LBP': '961', 'YER': '967', 'MRU': '222',
  'USD': '1', 'CAD': '1', 'GBP': '44', 'TRY': '90', 'EUR': '33',
};

/// رقم دولي لرابط واتساب. الرقم المحلي (0...) يأخذ مفتاح دولة المستخدم، والأرقام التي تبدأ بـ + أو 00 تبقى كما هي.
String? whatsappNumber(String raw, {String defaultCountryCode = '213'}) {
  final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.isEmpty) return null;
  if (digits.startsWith('+')) return digits.substring(1);
  if (digits.startsWith('00')) return digits.substring(2);
  if (digits.startsWith('0')) return '$defaultCountryCode${digits.substring(1)}';
  if (digits.length <= 9) return '$defaultCountryCode$digits';
  return digits;
}
