import 'package:car_care/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 13);

  test('الحالة بالتاريخ والمسافة', () {
    final oil = MaintItem.preset(ItemKind.oil)..dueKm = 50000;
    expect(oil.status(now, 49700), Status.soon);
    expect(oil.status(now, 50100), Status.overdue);
    expect(oil.status(now, 40000), Status.ok);
    final reg = MaintItem.preset(ItemKind.registration);
    expect(reg.status(now, 0), Status.unknown);
    reg.dueDate = DateTime(2027, 1, 5);
    expect(reg.daysLeft(now), 23);
    expect(reg.status(now, 0), Status.soon);
  });

  test('تم الآن يحسب الموعد التالي', () {
    final oil = MaintItem.preset(ItemKind.oil);
    oil.markDone(now, 48000);
    expect(oil.dueKm, 53000);
    expect(oil.dueDate, DateTime(2027, 6, 13));
    final ins = MaintItem.preset(ItemKind.insurance)..dueDate = DateTime(2026, 12, 20);
    ins.markDone(now, 48000);
    expect(ins.dueDate, DateTime(2026, 12, 20));
  });

  test('الترتيب وJSON', () {
    final car = Car(name: 'كامري', km: 50100);
    car.items.first.dueKm = 50000; // زيت متأخر
    car.items[1].dueDate = DateTime(2027, 6, 1); // فحص بعيد
    final s = car.sorted(now);
    expect(s.first.kind, ItemKind.oil);
    expect(s.last.kind, ItemKind.inspection);
    car.log.add(LogEntry(now, 50100, 'زيت', 120));
    final back = Car.fromJson(car.toJson());
    expect(back.items.length, car.items.length);
    expect(back.items.first.dueKm, 50000);
    expect(back.log.single.cost, 120);
  });
}
