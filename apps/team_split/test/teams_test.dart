import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:team_split/teams.dart';

List<Player> make(List<int> levels) => [for (var i = 0; i < levels.length; i++) Player(id: '$i', name: 'لاعب $i', level: levels[i])];

void main() {
  test('العشوائي يوزّع الجميع بأعداد متقاربة', () {
    final teams = splitTeams(make(List.filled(11, 2)), 3, balanced: false, rnd: math.Random(3));
    expect(teams.fold<int>(0, (s, t) => s + t.length), 11);
    final sizes = teams.map((t) => t.length).toList()..sort();
    expect(sizes.last - sizes.first, lessThanOrEqualTo(1));
  });

  test('المتوازن يقارب المستويات', () {
    for (var seed = 0; seed < 20; seed++) {
      final teams = splitTeams(make([3, 3, 3, 3, 2, 2, 1, 1, 1, 1]), 2, balanced: true, rnd: math.Random(seed));
      expect(teams[0].length, 5);
      expect((teamLevel(teams[0]) - teamLevel(teams[1])).abs(), lessThanOrEqualTo(1));
    }
  });

  test('لا يزيد عدد الفرق عن اللاعبين', () {
    expect(splitTeams(make([1, 2]), 5, balanced: true, rnd: math.Random()).length, 2);
  });
}
