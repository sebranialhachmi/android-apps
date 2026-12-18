import 'package:flutter_test/flutter_test.dart';
import 'package:savings_goals/goals.dart';

void main() {
  final now = DateTime(2026, 1, 1);

  test('التقدم والمتبقي', () {
    final g = Goal(id: '1', name: 'سيارة', target: 1000, entries: [Entry(amount: 250, at: now), Entry(amount: 150, at: now)]);
    expect(g.saved, 400);
    expect(g.remaining, 600);
    expect(g.progress, .4);
    expect(g.done, isFalse);
  });

  test('المبلغ الشهري اللازم', () {
    final g = Goal(id: '1', name: 'سفر', target: 6000, deadline: DateTime(2026, 7, 1));
    expect(g.monthsLeft(now), 6);
    expect(g.monthlyNeeded(now), 1000);
  });

  test('سحب يقلل المدخر ولا يجعل المتبقي سالبًا', () {
    final g = Goal(id: '1', name: 'x', target: 100, entries: [Entry(amount: 150, at: now), Entry(amount: -20, at: now)]);
    expect(g.saved, 130);
    expect(g.remaining, 0);
    expect(g.done, isTrue);
  });

  test('الحفظ والقراءة', () {
    final g = Goal(id: '1', name: 'زواج', target: 50000, deadline: DateTime(2027, 5, 1), icon: 4, entries: [Entry(amount: 10, at: now, note: 'أول')]);
    final b = Goal.fromJson(g.toJson());
    expect(b.saved, 10);
    expect(b.deadline, DateTime(2027, 5, 1));
    expect(b.entries.first.note, 'أول');
  });
}
