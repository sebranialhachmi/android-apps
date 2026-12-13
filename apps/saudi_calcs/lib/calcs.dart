/// قواعد الحساب. كل الأرقام هنا مأخوذة من مصادر منشورة (انظر README)
/// وقد تتغير؛ راجعها قبل كل تحديث للتطبيق.
library;

// ───────────────────────── مكافأة نهاية الخدمة ─────────────────────────
// نظام العمل السعودي، المادتان 84 و85:
// نصف أجر شهر عن كل سنة من السنوات الخمس الأولى، وأجر شهر عن كل سنة بعدها،
// وتُحسب أجزاء السنة بنسبتها. عند الاستقالة: أقل من سنتين لا شيء، من 2 إلى أقل
// من 5 الثلث، من 5 إلى أقل من 10 الثلثان، 10 فأكثر كاملة.

enum EndReason {
  /// انتهاء العقد أو إنهاء صاحب العمل له (غير المادة 80).
  contractEnd,

  /// استقالة العامل.
  resignation,

  /// حالات المكافأة الكاملة رغم ترك العمل: القوة القاهرة، أو العاملة التي تترك
  /// العمل خلال 6 أشهر من الزواج أو 3 أشهر من الوضع (المادة 87).
  fullAward,
}

const endReasonLabels = {
  EndReason.contractEnd: 'انتهاء العقد أو إنهاء صاحب العمل',
  EndReason.resignation: 'استقالة',
  EndReason.fullAward: 'قوة قاهرة، أو زواج العاملة أو وضعها (المادة 87)',
};

class EosResult {
  EosResult({
    required this.years,
    required this.fullAward,
    required this.factor,
  });

  /// مدة الخدمة بالسنوات (مع الكسور).
  final double years;

  /// المكافأة لو كانت كاملة.
  final double fullAward;

  /// النسبة المستحقة (1، أو 2/3، أو 1/3، أو 0).
  final double factor;

  double get award => fullAward * factor;
}

/// مدة الخدمة بالسنوات بين تاريخين (يوم المباشرة إلى آخر يوم عمل، شاملًا).
double serviceYears(DateTime start, DateTime end) {
  final s = DateTime.utc(start.year, start.month, start.day);
  final e = DateTime.utc(end.year, end.month, end.day);
  final days = e.difference(s).inDays + 1;
  return days <= 0 ? 0 : days / 365;
}

EosResult endOfService({
  required double monthlyWage,
  required double years,
  required EndReason reason,
}) {
  final first = years < 5 ? years : 5.0;
  final rest = years > 5 ? years - 5 : 0.0;
  final full = monthlyWage * (first * 0.5 + rest);
  double factor = 1;
  if (reason == EndReason.resignation) {
    if (years < 2) {
      factor = 0;
    } else if (years < 5) {
      factor = 1 / 3;
    } else if (years < 10) {
      factor = 2 / 3;
    }
  }
  return EosResult(years: years, fullAward: full, factor: factor);
}

// ───────────────────────── ضريبة القيمة المضافة ─────────────────────────

const vatRate = 0.15;

class VatResult {
  VatResult(this.net, this.vat);
  final double net;
  final double vat;
  double get gross => net + vat;
}

/// يضيف الضريبة على مبلغ قبل الضريبة.
VatResult vatAdd(double net) => VatResult(net, net * vatRate);

/// يستخرج الضريبة من مبلغ شامل للضريبة.
VatResult vatExtract(double gross) {
  final net = gross / (1 + vatRate);
  return VatResult(net, gross - net);
}

// ───────────────────────── التأمينات الاجتماعية ─────────────────────────
// الأجر الخاضع = الأساسي + السكن، بحد أعلى 45,000 ريال.
// السعودي المسجل قبل 3 يوليو 2024 (النظام السابق):
//   العامل 9% معاشات + 0.75% ساند = 9.75%
//   صاحب العمل 9% معاشات + 2% أخطار مهنية + 0.75% ساند = 11.75%
// السعودي المسجل لأول مرة من 3 يوليو 2024 (نظام التأمينات الجديد):
//   نسبة المعاشات على كل طرف ترتفع 0.5% كل 1 يوليو حتى 11%:
//   9% ثم 9.5% (يوليو 2025) ثم 10% (2026) ثم 10.5% (2027) ثم 11% (2028).
// غير السعودي: صاحب العمل 2% أخطار مهنية فقط، ولا يُقتطع من العامل.

const gosiWageCap = 45000.0;
final newSystemStart = DateTime(2024, 7, 3);

class GosiResult {
  GosiResult({
    required this.contributoryWage,
    required this.employeeRate,
    required this.employerRate,
    required this.grossSalary,
  });

  final double contributoryWage;
  final double employeeRate;
  final double employerRate;
  final double grossSalary;

  double get employeeShare => contributoryWage * employeeRate;
  double get employerShare => contributoryWage * employerRate;
  double get netSalary => grossSalary - employeeShare;
  double get totalShare => employeeShare + employerShare;
}

/// نسبة فرع المعاشات على كل طرف للمسجل الجديد في تاريخ معين.
double newEntrantAnnuityRate(DateTime at) {
  var rate = 0.09;
  for (var year = 2025; year <= 2028; year++) {
    if (!at.isBefore(DateTime(year, 7, 1))) rate += 0.005;
  }
  return rate;
}

GosiResult gosi({
  required bool saudi,
  required double basic,
  required double housing,
  double otherAllowances = 0,
  DateTime? registeredOn,
  DateTime? at,
}) {
  final wage = (basic + housing).clamp(0, gosiWageCap).toDouble();
  final gross = basic + housing + otherAllowances;
  if (!saudi) {
    return GosiResult(
      contributoryWage: wage,
      employeeRate: 0,
      employerRate: 0.02,
      grossSalary: gross,
    );
  }
  final isNew = registeredOn != null && !registeredOn.isBefore(newSystemStart);
  final annuity = isNew ? newEntrantAnnuityRate(at ?? DateTime.now()) : 0.09;
  return GosiResult(
    contributoryWage: wage,
    employeeRate: annuity + 0.0075,
    employerRate: annuity + 0.02 + 0.0075,
    grossSalary: gross,
  );
}
