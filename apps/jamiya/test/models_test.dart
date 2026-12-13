import 'package:flutter_test/flutter_test.dart';
import 'package:jamiya/models.dart';

void main() {
  Jamiya sample() => Jamiya(
        name: 'العائلة',
        amount: 1000,
        members: ['أ', 'ب', 'ج', 'د'],
        startYear: 2026,
        startMonth: 11,
        payDay: 31,
      );

  test('تواريخ الأدوار وآخر الشهر', () {
    final j = sample();
    expect(j.dateOf(0), DateTime(2026, 11, 30));
    expect(j.dateOf(1), DateTime(2026, 12, 31));
    expect(j.dateOf(3), DateTime(2027, 2, 28));
    expect(j.pot, 4000);
  });

  test('الشهر الحالي', () {
    final j = sample();
    expect(j.currentMonth(DateTime(2026, 12, 13)), 1);
    expect(j.currentMonth(DateTime(2026, 12, 31)), 1);
    expect(j.currentMonth(DateTime(2027, 3, 1)), 4);
  });

  test('الدفعات وJSON', () {
    final j = sample()
      ..togglePaid(1, 0)
      ..togglePaid(1, 2)
      ..received.add(0);
    expect(j.unpaid(1), [1, 3]);
    expect(j.collected(1), 2000);
    final back = Jamiya.fromJson(j.toJson());
    expect(back.isPaid(1, 2), isTrue);
    expect(back.received, {0});
    expect(back.monthText(1), contains('لم يُسجَّل دفع: ب، د'));
  });
}
