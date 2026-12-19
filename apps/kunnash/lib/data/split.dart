/// نموذج تقسيم المصاريف: مجموعات، أعضاء، مصاريف، أرصدة، وتسوية بأقل عدد تحويلات.
library;

import 'package:app_core/app_core.dart';

class Expense {
  Expense({String? id, required this.title, required this.amount, required this.payer, required this.among, DateTime? date})
    : id = id ?? newId(),
      date = date ?? DateTime.now();

  final String id;
  String title;
  double amount;

  /// رقم العضو الذي دفع، أو -1 إذا دُفع من صندوق الطلعة.
  int payer;

  bool get fromKitty => payer < 0;

  /// أرقام الأعضاء الذين يتقاسمون هذا المصروف بالتساوي.
  List<int> among;
  DateTime date;

  Map<String, dynamic> toJson() => {'id': id, 't': title, 'a': amount, 'p': payer, 'm': among, 'd': date.toIso8601String()};

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
    id: j['id'] as String?,
    title: j['t'] as String? ?? '',
    amount: (j['a'] as num).toDouble(),
    payer: j['p'] as int,
    among: (j['m'] as List).cast<int>(),
    date: DateTime.tryParse(j['d'] as String? ?? ''),
  );
}

class Transfer {
  Transfer(this.from, this.to, this.amount);
  final int from;
  final int to;
  final double amount;
}

class Group {
  Group({String? id, required this.name, required this.members, List<Expense>? expenses, this.currency, this.contribution = 0})
    : id = id ?? newId(),
      expenses = expenses ?? [];

  final String id;
  String name;
  final List<String> members;
  final List<Expense> expenses;

  /// عملة المجموعة (رمز)، أو العملة العامة للتطبيق إن تُركت فارغة.
  String? currency;

  /// ما يدفعه كل واحد في صندوق الطلعة (0 = بلا صندوق).
  double contribution;

  bool get hasKitty => contribution > 0;
  double get kittyTotal => contribution * members.length;
  double get kittySpent => expenses.where((e) => e.fromKitty).fold(0.0, (s, e) => s + e.amount);
  double get kittyLeft => kittyTotal - kittySpent;

  /// نصيب كل واحد من الباقي في الصندوق (موجب يرجع له، سالب يدفعه زيادة).
  double get kittyPerPerson => members.isEmpty ? 0 : kittyLeft / members.length;

  double get total => expenses.fold(0, (s, e) => s + e.amount);

  /// الرصيد: موجب = له، سالب = عليه.
  List<double> balances() {
    final b = List<double>.filled(members.length, 0);
    for (final e in expenses) {
      final among = e.among.where((i) => i >= 0 && i < members.length).toList();
      // مصاريف الصندوق تُحسب في الصندوق، لا بين الأشخاص.
      if (among.isEmpty || e.fromKitty || e.payer >= members.length) continue;
      b[e.payer] += e.amount;
      final share = e.amount / among.length;
      for (final i in among) {
        b[i] -= share;
      }
    }
    return b;
  }

  /// من يدفع لمن، بأقل عدد تحويلات تقريبًا (الأكبر دينًا للأكبر رصيدًا).
  List<Transfer> settle() {
    final b = balances();
    final debtors = <List<num>>[];
    final creditors = <List<num>>[];
    for (var i = 0; i < b.length; i++) {
      final v = (b[i] * 100).round() / 100;
      if (v < -0.009) debtors.add([i, -v]);
      if (v > 0.009) creditors.add([i, v]);
    }
    debtors.sort((x, y) => y[1].compareTo(x[1]));
    creditors.sort((x, y) => y[1].compareTo(x[1]));
    final out = <Transfer>[];
    var d = 0, c = 0;
    while (d < debtors.length && c < creditors.length) {
      final amt = debtors[d][1] < creditors[c][1] ? debtors[d][1] : creditors[c][1];
      out.add(Transfer(debtors[d][0].toInt(), creditors[c][0].toInt(), (amt * 100).round() / 100));
      debtors[d][1] -= amt;
      creditors[c][1] -= amt;
      if (debtors[d][1] < 0.01) d++;
      if (creditors[c][1] < 0.01) c++;
    }
    return out;
  }

  String summaryText() {
    final b = StringBuffer('$name\n${tr('المجموع', 'Total')}: ${Fmt.money(total, currency)}\n');
    if (hasKitty) {
      b.writeln(
        tr(
          'الصندوق: ${Fmt.money(kittyTotal, currency)} (${Fmt.money(contribution, currency)} على كل واحد)',
          'Kitty: ${Fmt.money(kittyTotal, currency)} (${Fmt.money(contribution, currency)} each)',
        ),
      );
      b.writeln(
        tr(
          'صُرف منه ${Fmt.money(kittySpent, currency)}، والباقي ${Fmt.money(kittyLeft, currency)}',
          'Spent ${Fmt.money(kittySpent, currency)}, left ${Fmt.money(kittyLeft, currency)}',
        ),
      );
    }
    final t = settle();
    if (t.isEmpty && hasKitty) {
      // لا ديون بين الأشخاص خارج الصندوق.
    } else if (t.isEmpty) {
      b.write(tr('الحساب متساوٍ، لا أحد عليه شيء.', 'All square, nobody owes anything.'));
    } else {
      b.writeln(tr('التسوية:', 'To settle:'));
      for (final x in t) {
        b.writeln(
          tr(
            '• ${members[x.from]} يدفع لـ ${members[x.to]}: ${Fmt.money(x.amount, currency)}',
            '• ${members[x.from]} pays ${members[x.to]}: ${Fmt.money(x.amount, currency)}',
          ),
        );
      }
    }
    return b.toString().trim();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'n': name,
    'm': members,
    'c': currency,
    'k': contribution,
    'e': [for (final e in expenses) e.toJson()],
  };

  factory Group.fromJson(Map<String, dynamic> j) => Group(
    id: j['id'] as String?,
    name: j['n'] as String? ?? '',
    members: (j['m'] as List).cast<String>(),
    currency: j['c'] as String?,
    contribution: (j['k'] as num?)?.toDouble() ?? 0,
    expenses: [for (final e in (j['e'] as List? ?? [])) Expense.fromJson((e as Map).cast<String, dynamic>())],
  );
}
