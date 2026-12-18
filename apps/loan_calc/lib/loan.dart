import 'dart:math' as math;

enum RateType { flat, reducing }

class LoanResult {
  const LoanResult({required this.principal, required this.months, required this.installment, required this.fee});
  final double principal;
  final int months;
  final double installment;
  final double fee;

  double get totalPaid => installment * months;
  double get profit => totalPaid - principal;
  double get costWithFee => totalPaid + fee;
}

/// القسط الشهري. [rate] النسبة السنوية (0.05 = 5%).
double installmentFor(double principal, double rate, int months, RateType type) {
  if (principal <= 0 || months <= 0) return 0;
  if (type == RateType.flat) {
    return principal * (1 + rate * months / 12) / months;
  }
  final i = rate / 12;
  if (i == 0) return principal / months;
  return principal * i / (1 - math.pow(1 + i, -months));
}

LoanResult calcLoan(double principal, double rate, int months, RateType type, {double feeRate = 0, double feeCap = 0}) {
  var fee = principal * feeRate;
  if (feeCap > 0 && fee > feeCap) fee = feeCap;
  return LoanResult(
    principal: principal,
    months: months,
    installment: installmentFor(principal, rate, months, type),
    fee: fee,
  );
}

/// المبلغ الحالي لأقساط [installment] لمدة [months] بنسبة شهرية [i].
double _pv(double installment, double i, int months) =>
    i == 0 ? installment * months : installment * (1 - math.pow(1 + i, -months)) / i;

/// النسبة السنوية الفعلية (المتناقصة) التي تعطي نفس القسط.
double effectiveAnnualRate(double principal, double installment, int months) {
  if (principal <= 0 || months <= 0 || installment * months <= principal) return 0;
  var lo = 0.0, hi = 1.0;
  for (var k = 0; k < 100; k++) {
    final mid = (lo + hi) / 2;
    if (_pv(installment, mid, months) > principal) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return (lo + hi) / 2 * 12;
}

/// أقصى مبلغ تمويل لقسط شهري معيّن.
double maxPrincipal(double installment, double rate, int months, RateType type) {
  if (installment <= 0 || months <= 0) return 0;
  if (type == RateType.flat) return installment * months / (1 + rate * months / 12);
  return _pv(installment, rate / 12, months);
}

class ScheduleRow {
  const ScheduleRow(this.month, this.payment, this.profit, this.principal, this.balance);
  final int month;
  final double payment;
  final double profit;
  final double principal;
  final double balance;
}

/// جدول السداد بطريقة الرصيد المتناقص بالنسبة الفعلية.
List<ScheduleRow> schedule(double principal, double installment, int months) {
  final i = effectiveAnnualRate(principal, installment, months) / 12;
  final rows = <ScheduleRow>[];
  var bal = principal;
  for (var m = 1; m <= months; m++) {
    final p = bal * i;
    var princ = installment - p;
    if (m == months) princ = bal;
    bal = math.max(0, bal - princ);
    rows.add(ScheduleRow(m, m == months ? princ + p : installment, p, princ, bal));
  }
  return rows;
}
