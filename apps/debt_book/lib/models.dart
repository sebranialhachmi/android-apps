/// بيانات دفتر الديون: أشخاص وحركات. لا يعتمد على الواجهة.
library;

enum EntryKind {
  /// أعطيتُ (بضاعة أو مال بالدَّين): يزيد ما لك عنده.
  gave,

  /// أخذتُ (سداد أو مال منه): يقلل ما لك عنده أو يجعل عليك له.
  got,
}

class Person {
  Person({required this.id, required this.name, this.phone = '', DateTime? createdAt})
      : createdAt = createdAt ?? DateTime.now();

  final String id;
  String name;
  String phone;
  final DateTime createdAt;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'phone': phone, 'created': createdAt.toIso8601String()};

  static Person fromJson(Map<String, dynamic> j) => Person(
        id: j['id'].toString(),
        name: j['name']?.toString() ?? '',
        phone: j['phone']?.toString() ?? '',
        createdAt: DateTime.tryParse(j['created']?.toString() ?? ''),
      );
}

class Entry {
  Entry({
    required this.id,
    required this.personId,
    required this.kind,
    required this.amount,
    this.note = '',
    DateTime? date,
    this.dueDate,
  }) : date = date ?? DateTime.now();

  final String id;
  final String personId;
  EntryKind kind;
  double amount;
  String note;
  DateTime date;

  /// موعد السداد (اختياري) ويُجدول له تذكير.
  DateTime? dueDate;

  /// أثر الحركة على الرصيد: موجب = لك، سالب = عليك.
  double get signed => kind == EntryKind.gave ? amount : -amount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'person': personId,
        'kind': kind.name,
        'amount': amount,
        'note': note,
        'date': date.toIso8601String(),
        'due': dueDate?.toIso8601String(),
      };

  static Entry fromJson(Map<String, dynamic> j) => Entry(
        id: j['id'].toString(),
        personId: j['person'].toString(),
        kind: EntryKind.values.byName(j['kind'] as String),
        amount: (j['amount'] as num).toDouble(),
        note: j['note']?.toString() ?? '',
        date: DateTime.tryParse(j['date']?.toString() ?? ''),
        dueDate: DateTime.tryParse(j['due']?.toString() ?? ''),
      );
}

class Ledger {
  Ledger({List<Person>? people, List<Entry>? entries})
      : people = people ?? [],
        entries = entries ?? [];

  final List<Person> people;
  final List<Entry> entries;

  List<Entry> entriesOf(String personId) =>
      entries.where((e) => e.personId == personId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  /// رصيد الشخص: موجب = لك عنده، سالب = عليك له.
  double balanceOf(String personId) => entries
      .where((e) => e.personId == personId)
      .fold(0.0, (sum, e) => sum + e.signed);

  /// مجموع ما لك عند الناس.
  double get totalToReceive => people
      .map((p) => balanceOf(p.id))
      .where((b) => b > 0)
      .fold(0.0, (a, b) => a + b);

  /// مجموع ما عليك للناس.
  double get totalToPay => people
      .map((p) => balanceOf(p.id))
      .where((b) => b < 0)
      .fold(0.0, (a, b) => a - b);

  /// أقرب موعد سداد قادم للشخص، إن وجد.
  DateTime? nextDue(String personId) {
    final now = DateTime.now();
    final dues = entries
        .where((e) => e.personId == personId && e.dueDate != null && e.dueDate!.isAfter(now))
        .map((e) => e.dueDate!)
        .toList()
      ..sort();
    return dues.isEmpty ? null : dues.first;
  }

  void removePerson(String id) {
    people.removeWhere((p) => p.id == id);
    entries.removeWhere((e) => e.personId == id);
  }

  /// آخر حركة للشخص (لترتيب القائمة).
  DateTime lastActivity(Person p) {
    final es = entries.where((e) => e.personId == p.id);
    if (es.isEmpty) return p.createdAt;
    return es.map((e) => e.date).reduce((a, b) => a.isAfter(b) ? a : b);
  }
}

/// يحوّل رقم الجوال إلى صيغة دولية لرابط واتساب.
/// يفهم الأرقام السعودية المحلية (05xxxxxxxx) والأرقام التي تبدأ بـ + أو 00.
String? whatsappNumber(String raw, {String defaultCountryCode = '966'}) {
  final digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.isEmpty) return null;
  if (digits.startsWith('+')) return digits.substring(1);
  if (digits.startsWith('00')) return digits.substring(2);
  if (digits.startsWith('0')) return '$defaultCountryCode${digits.substring(1)}';
  if (digits.length <= 9) return '$defaultCountryCode$digits';
  return digits;
}
