import 'package:estimation_calc/scoring.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('جاب طلبه مع كول وكان الوحيد', () {
    final r = [
      Bid(bid: 6, tricks: 6, call: true),
      Bid(bid: 3, tricks: 4),
      Bid(bid: 2, tricks: 1),
      Bid(bid: 1, tricks: 2),
    ];
    expect(validateRound(r), isNull);
    final res = scoreRounds([r]).first;
    // 6 + 10 + 10 كول + 10 الوحيد
    expect(res.scores[0], 36);
    expect(res.scores[1], -1);
    expect(res.scores[2], -1);
    expect(res.scores[3], -1);
  });

  test('داش في أوفر وأندر', () {
    final over = [Bid(dash: true), Bid(bid: 6, tricks: 6), Bid(bid: 5, tricks: 5), Bid(bid: 3, tricks: 2)];
    expect(kindOf(over), RoundKind.over);
    expect(scoreRounds([over]).first.scores[0], 25);
    final under = [Bid(dash: true, tricks: 1), Bid(bid: 5, tricks: 5), Bid(bid: 4, tricks: 4), Bid(bid: 3, tricks: 3)];
    expect(kindOf(under), RoundKind.under);
    expect(scoreRounds([under]).first.scores[0], -33);
  });

  test('مجموع الطلبات 13 مرفوض', () {
    final r = [Bid(bid: 4, tricks: 4), Bid(bid: 3, tricks: 3), Bid(bid: 3, tricks: 3), Bid(bid: 3, tricks: 3)];
    expect(validateRound(r), isNotNull);
  });

  test('خسر الجميع: ×2 ثم إلغاء و×4', () {
    final fail = [Bid(bid: 5, tricks: 4), Bid(bid: 4, tricks: 3), Bid(bid: 3, tricks: 5), Bid(bid: 2, tricks: 1)];
    final ok = [Bid(bid: 5, tricks: 5), Bid(bid: 4, tricks: 4), Bid(bid: 2, tricks: 3), Bid(bid: 1, tricks: 1)];
    final res = scoreRounds([fail, fail, ok]);
    expect(res[0].multiplier, 1);
    expect(res[0].allFailed, isTrue);
    expect(res[1].multiplier, 2);
    expect(res[1].cancelled, isTrue);
    expect(res[1].scores, [0, 0, 0, 0]);
    expect(res[2].multiplier, 4);
    expect(res[2].scores[0], (5 + 10) * 4);
  });

  test('حفظ واسترجاع اللعبة', () {
    final g = Game(players: ['أ', 'ب', 'ج', 'د'], rounds: [
      [Bid(bid: 1, tricks: 1, risk: true), Bid(dash: true), Bid(bid: 6, tricks: 6), Bid(bid: 5, tricks: 6)]
    ]);
    final back = Game.fromJson(g.toJson());
    expect(back.players.length, 4);
    expect(back.rounds.first.first.risk, isTrue);
    expect(back.rounds.first[1].dash, isTrue);
  });
}
