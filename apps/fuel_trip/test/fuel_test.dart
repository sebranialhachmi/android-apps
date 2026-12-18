import 'package:flutter_test/flutter_test.dart';
import 'package:fuel_trip/fuel.dart';

void main() {
  test('تكلفة رحلة ذهاب وعودة مقسومة', () {
    final r = tripCost(km: 950, l100: 10, price: 2.33, roundTrip: true, people: 4);
    expect(r.km, 1900);
    expect(r.liters, closeTo(190, 1e-9));
    expect(r.cost, closeTo(442.7, 1e-9));
    expect(r.perPerson, closeTo(110.675, 1e-9));
  });

  test('تحويل كم/لتر', () {
    expect(l100FromKmPerL(12.5), 8);
  });

  test('الاستهلاك الفعلي بين تعبئتين كاملتين', () {
    final d = DateTime(2026, 1, 1);
    final fills = [
      FillUp(id: '1', at: d, odometer: 10000, liters: 50, total: 116),
      FillUp(id: '2', at: d, odometer: 10300, liters: 20, total: 46, full: false),
      FillUp(id: '3', at: d, odometer: 10600, liters: 30, total: 70),
    ];
    final c = realConsumption(fills)!;
    expect(c.km, 600);
    expect(c.liters, 50);
    expect(c.kmPerL, 12);
    expect(c.costPerKm, closeTo(.1933, .001));
  });

  test('لا استهلاك بتعبئة واحدة', () {
    expect(realConsumption([FillUp(id: '1', at: DateTime(2026), odometer: 1, liters: 1, total: 1)]), isNull);
  });

  test('مصروف الشهر', () {
    final fills = [
      FillUp(id: '1', at: DateTime(2026, 3, 2), odometer: 1, liters: 1, total: 100),
      FillUp(id: '2', at: DateTime(2026, 3, 20), odometer: 2, liters: 1, total: 50),
      FillUp(id: '3', at: DateTime(2026, 4, 1), odometer: 3, liters: 1, total: 70),
    ];
    expect(monthSpend(fills, 2026, 3), 150);
  });
}
