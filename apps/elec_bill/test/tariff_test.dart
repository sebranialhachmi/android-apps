import 'package:elec_bill/tariff.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final res = categories.first;

  test('سكني 7000 كيلوواط في 30 يومًا', () {
    final b = calcBill(7000, res, 10);
    expect(b.lines.length, 2);
    expect(b.energy, closeTo(1380, 1e-9));
    expect(b.beforeVat, closeTo(1390, 1e-9));
    expect(b.total, closeTo(1598.5, 1e-9));
  });

  test('الشريحة الأولى تتغير مع أيام الفاتورة', () {
    final b = calcBill(4000, res, 10, days: 15);
    expect(b.lines.first.kwh, 3000);
    expect(b.lines.last.kwh, 1000);
  });

  test('الحكومي سعر واحد', () {
    final gov = categories.firstWhere((c) => c.id == 'gov');
    expect(calcBill(10000, gov, 0).energy, closeTo(3200, 1e-9));
  });

  test('استهلاك جهاز شهريًا', () {
    final a = Appliance(name: 'مكيف', watts: 1800, hours: 10, count: 2);
    expect(a.monthlyKwh, 1080);
  });
}
