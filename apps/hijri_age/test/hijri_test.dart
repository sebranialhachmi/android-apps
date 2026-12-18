import 'package:flutter_test/flutter_test.dart';
import 'package:hijri_age/hijri.dart';

void main() {
  test('تحويل معروف بتقويم أم القرى', () {
    // 1 رمضان 1445 = 11 مارس 2024
    expect(toHijri(DateTime(2024, 3, 11)), const HDate(1445, 9, 1));
    expect(toGregorian(const HDate(1445, 9, 1)), DateTime(2024, 3, 11));
    // 1 محرم 1446 = 7 يوليو 2024
    expect(toHijri(DateTime(2024, 7, 7)), const HDate(1446, 1, 1));
  });

  test('ذهاب وعودة لكل يوم في سنة', () {
    var d = DateTime(2025, 1, 1);
    for (var i = 0; i < 400; i++) {
      expect(toGregorian(toHijri(d)), d);
      d = DateTime(d.year, d.month, d.day + 1);
    }
  });

  test('العمر الميلادي', () {
    expect(gregAge(DateTime(1990, 5, 20), DateTime(2026, 12, 18)), (36, 6, 28));
    expect(gregAge(DateTime(2000, 12, 18), DateTime(2026, 12, 18)), (26, 0, 0));
    expect(gregAge(DateTime(2000, 1, 31), DateTime(2000, 3, 1)), (0, 1, 1));
  });

  test('العمر الهجري', () {
    final (y, m, d) = hijriAge(DateTime(1990, 5, 20), DateTime(2026, 12, 18));
    expect(y, inInclusiveRange(37, 38));
    expect(m, inInclusiveRange(0, 11));
    expect(d, inInclusiveRange(0, 29));
    expect(hijriAge(DateTime(2024, 3, 11), DateTime(2024, 3, 11)), (0, 0, 0));
  });

  test('عيد الميلاد القادم', () {
    expect(nextBirthday(DateTime(1990, 5, 20), DateTime(2026, 12, 18)), DateTime(2027, 5, 20));
    expect(nextBirthday(DateTime(1990, 12, 18), DateTime(2026, 12, 18)), DateTime(2026, 12, 18));
    expect(nextBirthday(DateTime(2000, 2, 29), DateTime(2026, 3, 1)), DateTime(2027, 2, 28));
  });

  test('المناسبات القادمة مرتبة', () {
    final list = upcoming(DateTime(2026, 12, 18));
    expect(list.length, 6);
    for (var i = 1; i < list.length; i++) {
      expect(list[i].date.isBefore(list[i - 1].date), isFalse);
    }
    expect(list.every((o) => !o.date.isBefore(DateTime(2026, 12, 18))), isTrue);
  });
}
