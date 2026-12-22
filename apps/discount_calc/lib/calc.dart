/// حسابات الخصم والنسبة المئوية.
library;

class DiscountResult {
  const DiscountResult({required this.original, required this.afterDiscount, required this.saved, required this.tax, required this.total});
  final double original;
  final double afterDiscount;
  final double saved;
  final double tax;
  final double total;
}

/// خصم أول ثم خصم إضافي اختياري (مثل 50% + 20%)، ثم ضريبة على السعر بعد الخصم.
DiscountResult discount(double price, double pct, {double extraPct = 0, double taxPct = 0}) {
  final after = price * (1 - pct / 100) * (1 - extraPct / 100);
  final tax = after * taxPct / 100;
  return DiscountResult(original: price, afterDiscount: after, saved: price - after, tax: tax, total: after + tax);
}

/// كم يساوي x% من y.
double percentOf(double x, double y) => y * x / 100;

/// x كم بالمئة من y.
double? whatPercent(double x, double y) => y == 0 ? null : x / y * 100;

/// نسبة التغير من القديم إلى الجديد (موجبة = زيادة).
double? change(double oldV, double newV) => oldV == 0 ? null : (newV - oldV) / oldV * 100;

/// السعر الأصلي إذا عرفت السعر بعد الخصم ونسبته.
double? originalFrom(double after, double pct) => pct >= 100 ? null : after / (1 - pct / 100);
