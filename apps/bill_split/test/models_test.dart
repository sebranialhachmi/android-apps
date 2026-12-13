import 'package:bill_split/models.dart';
import 'package:bill_split/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('أرصدة وتسوية ثلاثة أشخاص', () {
    final g = Group(name: 'رحلة', members: ['أحمد', 'سعد', 'خالد'], expenses: [
      Expense(title: 'سكن', amount: 300, payer: 0, among: [0, 1, 2]),
      Expense(title: 'بنزين', amount: 90, payer: 1, among: [0, 1, 2]),
    ]);
    final b = g.balances();
    expect(b[0], closeTo(170, 1e-9));
    expect(b[1], closeTo(-40, 1e-9));
    expect(b[2], closeTo(-130, 1e-9));
    final t = g.settle();
    expect(t.length, 2);
    expect(t.every((x) => x.to == 0), isTrue);
    expect(t.fold<double>(0, (s, x) => s + x.amount), closeTo(170, 1e-9));
  });

  test('مصروف بين بعض الأشخاص فقط', () {
    final g = Group(name: 'x', members: ['أ', 'ب', 'ج'], expenses: [
      Expense(title: 'قهوة', amount: 20, payer: 2, among: [0, 1]),
    ]);
    expect(g.settle().map((t) => '${t.from}>${t.to}:${t.amount}').toSet(), {'0>2:10.0', '1>2:10.0'});
  });

  test('JSON وقراءة الأسماء', () {
    final g = Group(name: 'x', members: ['أ', 'ب'], expenses: [Expense(title: 'y', amount: 5, payer: 1, among: [0, 1])]);
    final back = Group.fromJson(g.toJson());
    expect(back.expenses.single.payer, 1);
    expect(parseMembers('أحمد، سعد\nخالد,سعد'), ['أحمد', 'سعد', 'خالد']);
  });
}
