import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_daily/hadith.dart';

void main() {
  test('حديث مختلف كل يوم لمدة شهر', () {
    final seen = <int>{};
    for (var d = 1; d <= 31; d++) {
      seen.add(dayIndex(DateTime(2027, 1, d)));
    }
    expect(seen.length, 31);
    // نهاية الشهر وبدايته لا تتكرر
    expect(dayIndex(DateTime(2027, 1, 31)) == dayIndex(DateTime(2027, 2, 1)), isFalse);
  });

  test('ملف الأداة يطابق قائمة التطبيق بالترتيب', () {
    final xml = File('android/app/src/main/res/values/hadith.xml').readAsStringSync();
    final texts = RegExp(r'<string-array name="hadith_text">(.*?)</string-array>', dotAll: true).firstMatch(xml)!.group(1)!;
    final items = RegExp(r'<item>(.*?)</item>').allMatches(texts).map((m) => m.group(1)!).toList();
    expect(items.length, hadiths.length);
    expect(items.first, hadiths.first.$1);
  });
}
