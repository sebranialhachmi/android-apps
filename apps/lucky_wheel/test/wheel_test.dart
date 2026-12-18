import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lucky_wheel/wheel.dart';

void main() {
  test('العجلة تتوقف على القطعة المختارة', () {
    for (var n = 2; n <= 12; n++) {
      var from = 0.0;
      for (var i = 0; i < n; i++) {
        final r = targetRotation(index: i, count: n, from: from);
        expect(indexAt(r, n), i, reason: 'n=$n i=$i');
        expect(r > from, isTrue);
        from = r;
      }
    }
  });

  test('القرعة تسحب أسماء مختلفة', () {
    final r = drawMany(['أ', 'ب', 'ج', 'د'], 3, math.Random(1));
    expect(r.length, 3);
    expect(r.toSet().length, 3);
    expect(drawMany(['أ', 'ب'], 5, math.Random(1)).length, 2);
  });

  test('القوائم تُحفظ وتُقرأ', () {
    final l = defaultLists().first;
    final back = WheelList.fromJson(l.toJson());
    expect(back.items, l.items);
  });
}
