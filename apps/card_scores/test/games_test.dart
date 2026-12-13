import 'package:card_scores/games.dart';
import 'package:flutter_test/flutter_test.dart';

Match make(WinRule rule, int limit, int sides) => Match(
      id: 't',
      presetId: 'custom',
      mode: sides == 2 ? PlayMode.teams : PlayMode.players,
      rule: rule,
      limit: limit,
      names: List.generate(sides, (i) => 'P$i'),
    );

void main() {
  test('الوصول إلى الحد: الأعلى يفوز', () {
    final m = make(WinRule.highestToTarget, 152, 2);
    m.rounds.add([100, 40]);
    expect(m.winner, isNull);
    m.rounds.add([60, 20]);
    expect(m.totals, [160, 60]);
    expect(m.winner, 0);
  });

  test('تعادل فوق الحد يحتاج جولة فاصلة', () {
    final m = make(WinRule.highestToTarget, 41, 2);
    m.rounds.add([41, 41]);
    expect(m.winner, isNull);
    expect(m.isTieBreakNeeded, isTrue);
    m.rounds.add([3, -2]);
    expect(m.winner, 0);
  });

  test('الهاند: الأقل بعد عدد الجولات يفوز', () {
    final m = make(WinRule.lowestAfterRounds, 3, 4);
    m.rounds.addAll([
      [-30, 60, 100, 30],
      [30, 0, 200, -30],
    ]);
    expect(m.winner, isNull);
    m.rounds.add([0, 30, 0, 60]);
    expect(m.totals, [0, 90, 300, 60]);
    expect(m.winner, 0);
  });

  test('الكونكان: آخر من يبقى يفوز', () {
    final m = make(WinRule.eliminationAt, 101, 3);
    m.rounds.add([50, 110, 20]);
    expect(m.eliminated, {1});
    expect(m.winner, isNull);
    m.rounds.add([60, 0, 10]);
    expect(m.eliminated, {0, 1});
    expect(m.winner, 2);
  });

  test('صكة جديدة تحفظ عدد الصكات', () {
    final m = make(WinRule.highestToTarget, 10, 2)..rounds.add([12, 3]);
    final next = m.rematch('n');
    expect(next.seriesWins, [1, 0]);
    expect(next.rounds, isEmpty);
    expect(next.names, m.names);
  });

  test('الحفظ والاسترجاع JSON', () {
    final m = make(WinRule.highestAfterRounds, 20, 4)..rounds.add([1, -2, 3, 4]);
    final back = Match.fromJson(m.toJson());
    expect(back.totals, m.totals);
    expect(back.rule, m.rule);
    expect(back.names, m.names);
  });

  test('كل الإعدادات الجاهزة لها اسم وحد صالح', () {
    for (final p in presets) {
      expect(p.name, isNotEmpty);
      expect(p.limit, greaterThan(0));
      expect(p.modes, isNotEmpty);
    }
  });
}
