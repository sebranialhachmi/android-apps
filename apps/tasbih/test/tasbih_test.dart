import 'package:flutter_test/flutter_test.dart';
import 'package:tasbih/tasbih.dart';

void main() {
  test('الضغط وإكمال الهدف', () {
    expect(press(0, 33), (1, false));
    expect(press(32, 33), (33, true));
    expect(press(65, 33), (66, true));
    expect(press(5, 0), (6, false));
  });

  test('إحصاء الأيام والتتابع', () {
    final s = DayStats();
    final today = DateTime(2026, 12, 18);
    s.add(today, 10);
    s.add(DateTime(2026, 12, 17), 5);
    s.add(DateTime(2026, 12, 16), 1);
    s.add(DateTime(2026, 12, 10), 3);
    expect(s.on(today), 10);
    expect(s.total, 19);
    expect(s.lastWeek(today), [0, 0, 0, 0, 1, 5, 10]);
    expect(s.streak(today), 3);
    expect(s.streak(DateTime(2026, 12, 19)), 3);
    expect(DayStats.fromJson(s.toJson()).total, 19);
  });
}
