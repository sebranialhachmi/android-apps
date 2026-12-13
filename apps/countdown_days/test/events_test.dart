import 'package:countdown_days/events.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 13, 15, 30);

  test('رمضان والعيدان بتقويم أم القرى', () {
    final byId = {for (final e in builtInEvents()) e.id: e};
    expect(byId['ramadan']!.next(now), DateTime(2027, 2, 8));
    expect(byId['fitr']!.next(now), DateTime(2027, 3, 9));
    expect(byId['adha']!.next(now), DateTime(2027, 5, 16));
    expect(byId['hijri_new_year']!.next(now), DateTime(2027, 6, 6));
    expect(byId['ramadan']!.daysLeft(now), 57);
  });

  test('السنوي الميلادي ينتقل للسنة التالية بعد مروره', () {
    final national = builtInEvents().firstWhere((e) => e.id == 'national_day');
    expect(national.next(now), DateTime(2027, 9, 23));
    final today = CountdownEvent(id: 'x', title: 't', repeat: Repeat.yearly, date: DateTime(1990, 12, 13));
    expect(today.daysLeft(now), 0);
  });

  test('الشهري: اليوم 27 واليوم 31 في شهر قصير', () {
    final salary = CountdownEvent(id: 's', title: 'الراتب', repeat: Repeat.monthly, dayOfMonth: 27);
    expect(salary.next(now), DateTime(2026, 12, 27));
    expect(salary.next(DateTime(2026, 12, 28)), DateTime(2027, 1, 27));
    final last = CountdownEvent(id: 'l', title: 'آخر الشهر', repeat: Repeat.monthly, dayOfMonth: 31);
    expect(last.next(DateTime(2027, 2, 10)), DateTime(2027, 2, 28));
  });

  test('المرة الواحدة تظهر بالسالب بعد مرورها، والحفظ والاسترجاع', () {
    final trip = CountdownEvent(id: 't', title: 'السفر', repeat: Repeat.once, date: DateTime(2026, 12, 10), icon: 6);
    expect(trip.daysLeft(now), -3);
    final back = CountdownEvent.fromJson(trip.toJson());
    expect(back.title, 'السفر');
    expect(back.icon, 6);
    expect(back.daysLeft(now), -3);
  });
}
