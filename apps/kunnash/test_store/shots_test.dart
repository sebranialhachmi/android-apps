// ignore_for_file: invalid_use_of_visible_for_testing_member
// لقطات شاشة المتجر لكنّاش. التشغيل: flutter test test_store
import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kunnash/config.dart';
import 'package:kunnash/data/app_data.dart';
import 'package:kunnash/data/catalog.dart';
import 'package:kunnash/data/debts.dart';
import 'package:kunnash/data/extras.dart';
import 'package:kunnash/data/models.dart';
import 'package:kunnash/data/subs.dart';
import 'package:kunnash/pages/root_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../tools/store_shots/shots.dart';

const app = 'kunnash';

Future<AppData> sample() async {
  SharedPreferences.setMockInitialValues({'core_currency': 'SAR'});
  LocalStore.resetForTests();
  final d = AppData(await LocalStore.open());
  await d.setCurrency('SAR');
  d.profile
    ..name = 'أحمد'
    ..income = 9000
    ..payday = 27;
  d.isSetUp = true;
  final now = DateTime.now();
  DateTime day(int ago) => now.subtract(Duration(days: ago));
  await d.addTxn(Txn(type: TxnType.income, amount: 9000, categoryId: 'salary', date: day(6)));
  for (final (amt, cat, note, ago) in [
    (420.0, 'food', 'مقاضي البيت', 1),
    (180.0, 'transport', 'بنزين', 2),
    (350.0, 'bills', 'فاتورة الكهرباء', 3),
    (260.0, 'shopping', 'ملابس العيد', 4),
    (90.0, 'fun', 'مطعم مع الأصدقاء', 5),
    (150.0, 'health', 'صيدلية', 5),
  ]) {
    await d.addTxn(Txn(type: TxnType.expense, amount: amt, categoryId: cat, note: note, date: day(ago)));
  }
  final pot = Pot(name: 'العمرة', icon: 14, color: 11, target: 6000);
  d.pots.add(pot);
  await d.movePot(pot, 3600);
  final pot2 = Pot(name: 'الطوارئ', icon: 26, color: 0, target: 5000);
  d.pots.add(pot2);
  await d.movePot(pot2, 1200);
  final p1 = Person(name: 'خالد');
  final p2 = Person(name: 'سارة');
  d.ledger.people.addAll([p1, p2]);
  d.ledger.entries.add(DebtEntry(personId: p1.id, kind: DebtKind.gave, amount: 500, wallet: false));
  d.ledger.entries.add(DebtEntry(personId: p2.id, kind: DebtKind.got, amount: 300, wallet: false));
  d.subs.add(Subscription(id: 'n', name: 'Netflix', amount: 45, cycle: Cycle.monthly, startDate: day(20)));
  d.subs.add(Subscription(id: 's', name: 'باقة الجوال', amount: 115, cycle: Cycle.monthly, startDate: day(10)));
  d.installments.add(Installment(name: 'هاتف جديد', total: 3000, monthly: 500, payDay: 5,
      payments: [AccountMove(amount: 500, date: day(40)), AccountMove(amount: 500, date: day(10))]));
  await d.save();
  return d;
}

void main() {
  setUpAll(() async {
    AdsService.disabled = true;
    AppData.testMode = true;
    await loadStoreFonts();
  });

  testWidgets('store shots', (tester) async {
    setupShotView(tester);
    final d = await sample();
    await tester.pumpWidget(shotFrame(CoreApp(config: appConfig, home: RootPage(data: d))));
    await tester.pumpAndSettle();
    await precacheAll(tester);
    await takeShot(tester, app, '01_home');

    Future<void> tab(String label) async {
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
      await tester.pumpAndSettle();
    }

    await tab('مصاريفي');
    await takeShot(tester, app, '02_spending');
    await tab('الحصالة');
    await takeShot(tester, app, '03_savings');
    await tab('الديون');
    await takeShot(tester, app, '04_debts');
    await tab('اشتراكاتي');
    await takeShot(tester, app, '05_subs');
  });
}
