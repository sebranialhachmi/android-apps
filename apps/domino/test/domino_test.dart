import 'package:domino/domino.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('أول من يصل للحد يفوز، والصكة الثانية تحسب الفوز', () {
    final g = Game(names: ['نحن', 'هم'], target: 101);
    g.rounds.add(Round(winner: 0, points: 60));
    g.rounds.add(Round(winner: 1, points: 30));
    expect(g.winner, isNull);
    expect(g.leader, 0);
    expect(g.remaining(1), 71);
    g.rounds.add(Round(winner: 0, points: 45));
    expect(g.totals, [105, 30]);
    expect(g.winner, 0);
    final next = g.rematch();
    expect(next.series, [1, 0]);
    expect(next.rounds, isEmpty);
    expect(Game.fromJson(g.toJson()).totals, [105, 30]);
  });

  test('الأحجار: 28 حجرًا ومجموعها 168، والتقريب لأقرب 5', () {
    expect(allTiles.length, 28);
    expect(pips(allTiles), 168);
    expect(pips([(6, 6), (5, 3)]), 20);
    expect(roundTo5(23), 25);
    expect(roundTo5(22), 20);
  });

  test('التعادل في الصدارة لا يعلن فائزًا', () {
    final g = Game(names: ['أ', 'ب', 'ج'], target: 50, teams: false);
    g.rounds.add(Round(winner: 0, points: 50));
    g.rounds.add(Round(winner: 1, points: 50));
    expect(g.winner, isNull);
  });
}
