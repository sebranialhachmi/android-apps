import 'package:flutter_test/flutter_test.dart';
import 'package:saudi_calcs/calcs.dart';

void main() {
  test('نهاية الخدمة: 3 سنوات و8 سنوات', () {
    expect(endOfService(monthlyWage: 10000, years: 3, reason: EndReason.contractEnd).award, 15000);
    // 5 سنوات × نصف شهر + 3 سنوات × شهر = 2.5 + 3 = 5.5 شهر
    expect(endOfService(monthlyWage: 10000, years: 8, reason: EndReason.contractEnd).award, 55000);
  });

  test('نهاية الخدمة: نسب الاستقالة', () {
    double r(double y) => endOfService(monthlyWage: 6000, years: y, reason: EndReason.resignation).award;
    expect(r(1.9), 0);
    expect(r(3), closeTo(6000 * 1.5 / 3, 0.001));
    expect(r(7), closeTo(6000 * 4.5 * 2 / 3, 0.001));
    expect(r(12), 6000 * 9.5);
    expect(endOfService(monthlyWage: 6000, years: 3, reason: EndReason.fullAward).award, 9000);
  });

  test('مدة الخدمة بالأيام', () {
    expect(serviceYears(DateTime(2021, 1, 1), DateTime(2021, 12, 31)), 1);
    expect(serviceYears(DateTime(2025, 1, 1), DateTime(2024, 1, 1)), 0);
  });

  test('الضريبة 15%', () {
    expect(vatAdd(100).gross, closeTo(115, 1e-9));
    final x = vatExtract(115);
    expect(x.net, closeTo(100, 1e-9));
    expect(x.vat, closeTo(15, 1e-9));
  });

  test('التأمينات: النظام السابق', () {
    final r = gosi(saudi: true, basic: 8000, housing: 2000, otherAllowances: 500, registeredOn: DateTime(2019));
    expect(r.employeeRate, closeTo(0.0975, 1e-9));
    expect(r.employerRate, closeTo(0.1175, 1e-9));
    expect(r.employeeShare, closeTo(975, 1e-6));
    expect(r.netSalary, closeTo(10500 - 975, 1e-6));
  });

  test('التأمينات: المسجل الجديد حسب التاريخ والحد الأعلى', () {
    final reg = DateTime(2024, 9, 1);
    double emp(DateTime at) => gosi(saudi: true, basic: 10000, housing: 0, registeredOn: reg, at: at).employeeRate;
    expect(emp(DateTime(2025, 6, 30)), closeTo(0.0975, 1e-9));
    expect(emp(DateTime(2025, 7, 1)), closeTo(0.1025, 1e-9));
    expect(emp(DateTime(2026, 12, 13)), closeTo(0.1075, 1e-9));
    expect(emp(DateTime(2030, 1, 1)), closeTo(0.1175, 1e-9));
    final capped = gosi(saudi: true, basic: 50000, housing: 10000, registeredOn: DateTime(2010));
    expect(capped.contributoryWage, 45000);
  });

  test('التأمينات: غير السعودي', () {
    final r = gosi(saudi: false, basic: 5000, housing: 1250);
    expect(r.employeeShare, 0);
    expect(r.employerShare, closeTo(125, 1e-9));
    expect(r.netSalary, 6250);
  });
}
