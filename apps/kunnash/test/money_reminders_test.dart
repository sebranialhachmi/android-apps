import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kunnash/data/app_data.dart';
import 'package:kunnash/data/debts.dart';
import 'package:kunnash/data/catalog.dart';
import 'package:kunnash/data/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppData.testMode = true;
  });

  test('planSchedule splits 10,000 into 2,000 x5, last is remainder', () {
    expect(planSchedule(10000, 2000), [2000, 2000, 2000, 2000, 2000]);
    expect(planSchedule(-7000, 2000), [2000, 2000, 2000, 1000]);
    expect(planSchedule(0, 2000), isEmpty);
  });

  test('plan reminders: ask him to send 2,000 on plan day, 3 months, with what is left', () async {
    final d = AppData(await LocalStore.open());
    final p = Person(name: 'أحمد', planAmount: 2000, planDay: 5);
    d.ledger.people.add(p);
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.gave, amount: 10000, date: DateTime(2027, 1, 1)));
    final rs = d.moneyReminders(DateTime(2027, 1, 2, 9)).where((r) => r.title.contains('أحمد')).toList();
    expect(rs.length, 3);
    expect(rs.first.at, DateTime(2027, 1, 5, 10));
    expect(rs.first.title, contains('اطلب منه'));
    expect(rs.first.body, contains('8,000'));
    expect(rs.last.at, DateTime(2027, 3, 5, 10));
  });

  test('plan reminder skips this month once a payment is recorded', () async {
    final d = AppData(await LocalStore.open());
    final p = Person(name: 'سعيد', planAmount: 2000, planDay: 20);
    d.ledger.people.add(p);
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.got, amount: 6000, date: DateTime(2026, 12, 1)));
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.gave, amount: 2000, date: DateTime(2027, 1, 3)));
    final rs = d.moneyReminders(DateTime(2027, 1, 4)).where((r) => r.title.contains('سعيد')).toList();
    expect(rs.first.title, contains('أرسل له'));
    expect(rs.first.at, DateTime(2027, 2, 20, 10));
    expect(rs.length, 2); // بقي 4,000 = دفعتان
  });

  test('monthly report, debts summary and switches', () async {
    final d = AppData(await LocalStore.open());
    final p = Person(name: 'علي');
    d.ledger.people.add(p);
    d.ledger.entries.add(DebtEntry(personId: p.id, kind: DebtKind.gave, amount: 3000));
    d.txns.add(Txn(type: TxnType.expense, amount: 1500, categoryId: 'food', date: DateTime(2027, 1, 2)));
    var rs = d.moneyReminders(DateTime(2027, 1, 3));
    expect(rs.any((r) => r.at == DateTime(2027, 2, 1, 10) && r.body.contains('1,500')), isTrue);
    expect(rs.any((r) => r.at == DateTime(2027, 1, 15, 11) && r.body.contains('علي')), isTrue);
    await d.store.setBool('notif_monthly', false);
    await d.store.setBool('notif_debts', false);
    rs = d.moneyReminders(DateTime(2027, 1, 3));
    expect(rs, isEmpty);
  });
}
