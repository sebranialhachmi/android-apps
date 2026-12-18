import 'package:flutter_test/flutter_test.dart';
import 'package:loan_calc/loan.dart';

void main() {
  test('النسبة الثابتة', () {
    final r = calcLoan(100000, .05, 60, RateType.flat);
    expect(r.installment, closeTo(2083.33, .01));
    expect(r.profit, closeTo(25000, .01));
  });

  test('الرصيد المتناقص', () {
    final r = calcLoan(100000, .06, 12, RateType.reducing);
    expect(r.installment, closeTo(8606.64, .01));
  });

  test('النسبة الفعلية أعلى من الثابتة', () {
    final a = installmentFor(100000, .05, 60, RateType.flat);
    final apr = effectiveAnnualRate(100000, a, 60);
    expect(apr, closeTo(.0919, .001));
  });

  test('أقصى مبلغ يرجع لنفس القسط', () {
    for (final t in RateType.values) {
      final p = maxPrincipal(3000, .045, 72, t);
      expect(installmentFor(p, .045, 72, t), closeTo(3000, 1e-6));
    }
  });

  test('الرسوم لها حد أعلى', () {
    expect(calcLoan(1000000, .05, 60, RateType.flat, feeRate: .01, feeCap: 5000).fee, 5000);
  });

  test('جدول السداد ينتهي بصفر', () {
    final a = installmentFor(50000, .04, 36, RateType.flat);
    final rows = schedule(50000, a, 36);
    expect(rows.length, 36);
    expect(rows.last.balance, closeTo(0, 1e-6));
    expect(rows.fold<double>(0, (s, r) => s + r.principal), closeTo(50000, 1e-6));
  });
}
