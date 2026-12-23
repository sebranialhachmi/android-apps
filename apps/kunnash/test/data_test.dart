import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kunnash/data/app_data.dart';
import 'package:kunnash/data/extras.dart';
import 'package:kunnash/data/coach.dart';
import 'package:kunnash/data/catalog.dart';
import 'package:kunnash/data/debts.dart';
import 'package:kunnash/data/models.dart';
import 'package:kunnash/data/split.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppData> fresh([Map<String, Object> init = const {}]) async {
  SharedPreferences.setMockInitialValues(init);
  LocalStore.resetForTests();
  return AppData(await LocalStore.open());
}

void main() {
  test('الشراء ينقص من الرصيد مباشرة', () async {
    final d = await fresh();
    await d.addTxn(Txn(type: TxnType.income, amount: 7000, categoryId: 'salary'));
    await d.addTxn(Txn(type: TxnType.expense, amount: 2000, categoryId: 'shopping', note: 'هاتف'));
    expect(d.balance, 5000);
    final m = DateTime(DateTime.now().year, DateTime.now().month);
    expect(d.incomeIn(m), 7000);
    expect(d.spentIn(m), 2000);
    expect(d.spendingByCategory(m).first.$1.id, 'shopping');
  });

  test('الصندوق: الإيداع ينقص الرصيد، والصرف منه لا ينقصه', () async {
    final d = await fresh();
    await d.addTxn(Txn(type: TxnType.income, amount: 1000, categoryId: 'salary'));
    final pot = Pot(name: 'العلاج', icon: 12, color: 4);
    d.pots.add(pot);
    await d.movePot(pot, 300);
    expect(d.balance, 700);
    await d.addTxn(Txn(type: TxnType.expense, amount: 100, categoryId: 'health', potId: pot.id));
    expect(d.balance, 700);
    expect(d.potBalance(pot), 200);
    await d.movePot(pot, -50);
    expect(d.balance, 750);
    await d.removePot(pot);
    expect(d.balance, 900); // ما تبقى رجع، ومصروف العلاج صار من الرصيد
  });

  test('الديون النقدية تؤثر على الرصيد', () async {
    final d = await fresh();
    await d.addTxn(Txn(type: TxnType.income, amount: 1000, categoryId: 'salary'));
    final p = Person(name: 'أحمد');
    d.ledger.people.add(p);
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.gave, amount: 400));
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.gave, amount: 50, wallet: false));
    expect(d.balance, 600);
    expect(d.ledger.totalToReceive, 450);
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.got, amount: 150));
    expect(d.balance, 750);
    expect(d.ledger.balanceOf(p.id), 300);
  });

  test('الراتب التلقائي يضاف مرة لكل شهر', () async {
    final d = await fresh();
    d.profile
      ..income = 7000
      ..payday = 27
      ..autoSalary = true
      ..lastSalary = '2026-10';
    expect(await d.ensureSalary(DateTime(2026, 12, 26)), 1); // نوفمبر فقط
    expect(await d.ensureSalary(DateTime(2026, 12, 27)), 1); // ديسمبر
    expect(await d.ensureSalary(DateTime(2026, 12, 30)), 0);
    expect(d.balance, 14000);
  });

  test('الحفظ والتحميل واللغة والعملة', () async {
    final d = await fresh();
    await d.setLanguage('en');
    await d.setCurrency('USD');
    await d.addTxn(Txn(type: TxnType.income, amount: 10, categoryId: 'salary'));
    expect(Fmt.money(10), '10 \$');
    LocalStore.resetForTests();
    final again = AppData(await LocalStore.open());
    expect(again.profile.currency, 'USD');
    expect(again.txns.length, 1);
    expect(CoreLang.isEn, isTrue);
    expect(again.category('food').name, 'Food');
    await again.setLanguage('ar');
    expect(again.category('food').name, 'طعام');
    expect(currencyOf('XXX').code, 'USD');
  });

  test('صندوق الطلعة: 3000 على كل واحد والمصاريف تنقص منه', () {
    final g = Group(name: 'رحلة', members: ['أنا', 'أحمد', 'خالد'], contribution: 3000);
    expect(g.kittyTotal, 9000);
    g.expenses.add(Expense(title: 'بنزين', amount: 1500, payer: -1, among: [0, 1, 2]));
    g.expenses.add(Expense(title: 'غداء', amount: 2100, payer: -1, among: [0, 1, 2]));
    expect(g.kittyLeft, 5400);
    expect(g.kittyPerPerson, 1800);
    expect(g.settle(), isEmpty);
    g.expenses.add(Expense(title: 'قهوة', amount: 300, payer: 1, among: [0, 1, 2]));
    expect(g.settle().length, 2);
    expect(Group.fromJson(g.toJson()).kittyLeft, 5400);
  });

  test('مسح كل البيانات', () async {
    final d = await fresh();
    await d.addTxn(Txn(type: TxnType.income, amount: 10, categoryId: 'salary'));
    d.isSetUp = true;
    await d.wipe();
    expect(d.txns, isEmpty);
    expect(d.isSetUp, isFalse);
    expect(d.balance, 0);
  });

  test('المشتريات والملاحظات والمحفظة تُحفظ وتُسترجع', () async {
    final d = await fresh();
    d.shopping.add(ShopItem(name: 'حليب', qty: 2, price: 120));
    d.notes.add(Note(title: 'قائمة', body: 'شيء'));
    d.accounts.add(Account(name: 'يورو', currency: 'EUR', moves: [AccountMove(amount: 300)]));
    await d.save();
    final m = d.exportMap();
    await d.wipe();
    expect(d.shopping, isEmpty);
    await d.importMap(m);
    expect(d.shopping.single.total, 240);
    expect(d.notes.single.title, 'قائمة');
    expect(d.accounts.single.balance, 300);
    expect(parseQuickItem('طماطم ٣'), ('طماطم', 3));
  });

  test('هدف بالأقساط: الباقي والنسبة والموعد', () async {
    final d = await fresh();
    final i = Installment(name: 'جوال', total: 10000, monthly: 1000, payDay: 5);
    d.installments.add(i);
    expect(i.monthsLeft, 10);
    i.payments.add(AccountMove(amount: 5000, date: DateTime(2026, 12, 3)));
    expect(i.progress, .5);
    expect(i.left, 5000);
    expect(i.nextDue(DateTime(2026, 12, 10)), DateTime(2027, 1, 5));
    expect(i.nextDue(DateTime(2027, 1, 2)), DateTime(2027, 1, 5));
    expect(coachLine(d, DateTime(2027, 1, 3)), contains('جوال'));
    i.payments.add(AccountMove(amount: 5000));
    expect(i.done, isTrue);
    expect(Installment.fromJson(i.toJson()).paid, 10000);
  });
}
