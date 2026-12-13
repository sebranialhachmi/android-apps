import 'package:flutter_test/flutter_test.dart';
import 'package:subs_tracker/models.dart';

Subscription sub(Cycle c, DateTime start, double amount) =>
    Subscription(id: 'x', name: 'n', amount: amount, cycle: c, startDate: start);

void main() {
  final now = DateTime(2026, 12, 13, 18);

  test('التجديد الشهري ونهاية الشهر', () {
    final s = sub(Cycle.monthly, DateTime(2026, 1, 31), 49);
    expect(s.nextRenewal(now), DateTime(2026, 12, 31));
    expect(s.nextRenewal(DateTime(2027, 2, 5)), DateTime(2027, 2, 28));
    expect(s.daysLeft(now), 18);
  });

  test('السنوي والأسبوعي وربع السنوي', () {
    expect(sub(Cycle.yearly, DateTime(2024, 3, 1), 1).nextRenewal(now), DateTime(2027, 3, 1));
    expect(sub(Cycle.weekly, DateTime(2026, 12, 1), 1).nextRenewal(now), DateTime(2026, 12, 15));
    expect(sub(Cycle.quarterly, DateTime(2026, 2, 13), 1).nextRenewal(now), DateTime(2027, 2, 13));
    expect(sub(Cycle.monthly, DateTime(2026, 12, 13), 1).daysLeft(now), 0);
    expect(sub(Cycle.monthly, DateTime(2027, 4, 1), 1).nextRenewal(now), DateTime(2027, 4, 1));
  });

  test('المجاميع تتجاهل المتوقف', () {
    final a = sub(Cycle.monthly, now, 30);
    final b = sub(Cycle.yearly, now, 120);
    final c = sub(Cycle.monthly, now, 100)..paused = true;
    final t = Totals.of([a, b, c]);
    expect(t.monthly, 40);
    expect(t.yearly, 480);
    expect(t.activeCount, 2);
  });

  test('الحفظ والاسترجاع', () {
    final a = sub(Cycle.quarterly, DateTime(2026, 5, 2), 75.5)..remindDaysBefore = 7;
    final b = Subscription.fromJson(a.toJson());
    expect(b.cycle, Cycle.quarterly);
    expect(b.amount, 75.5);
    expect(b.remindDaysBefore, 7);
  });
}
