/// قواعد حساب الإستيميشن (13 أكلة في كل جولة، 4 لاعبين).
/// المصدر: قواعد Jawaker المنشورة للإستيميشن.
library;

const totalTricks = 13;
const defaultRounds = 18;

class Bid {
  Bid({this.bid = 0, this.tricks = 0, this.call = false, this.withCall = false, this.dash = false, this.risk = false});

  int bid;
  int tricks;

  /// صاحب أعلى طلب (كول).
  bool call;

  /// طلب نفس رقم صاحب الكول (ويذ).
  bool withCall;

  /// داش كول: طلب صفر معلن.
  bool dash;

  /// ريسك.
  bool risk;

  bool get made => dash ? tricks == 0 : tricks == bid;

  Map<String, dynamic> toJson() =>
      {'b': bid, 't': tricks, 'c': call, 'w': withCall, 'd': dash, 'r': risk};

  factory Bid.fromJson(Map<String, dynamic> j) => Bid(
        bid: j['b'] as int? ?? 0,
        tricks: j['t'] as int? ?? 0,
        call: j['c'] as bool? ?? false,
        withCall: j['w'] as bool? ?? false,
        dash: j['d'] as bool? ?? false,
        risk: j['r'] as bool? ?? false,
      );

  Bid copy() => Bid.fromJson(toJson());
}

enum RoundKind { over, under }

class RoundResult {
  RoundResult(this.scores, this.multiplier, this.cancelled, this.allFailed);
  final List<int> scores;
  final int multiplier;
  final bool cancelled;
  final bool allFailed;
}

/// أخطاء الإدخال قبل حفظ الجولة، أو null إذا كانت سليمة.
String? validateRound(List<Bid> bids) {
  final tricks = bids.fold<int>(0, (s, b) => s + b.tricks);
  if (tricks != totalTricks) return 'مجموع الأكلات يجب أن يكون 13 (الآن $tricks).';
  final total = bids.fold<int>(0, (s, b) => s + (b.dash ? 0 : b.bid));
  if (total == totalTricks) return 'مجموع الطلبات لا يكون 13. غيّر طلب آخر لاعب.';
  if (bids.where((b) => b.call).length > 1) return 'الكول للاعب واحد فقط.';
  return null;
}

RoundKind kindOf(List<Bid> bids) =>
    bids.fold<int>(0, (s, b) => s + (b.dash ? 0 : b.bid)) > totalTricks ? RoundKind.over : RoundKind.under;

/// نقاط لاعب واحد في جولة، قبل المضاعفة.
int playerScore(Bid b, List<Bid> all, RoundKind kind) {
  final winners = all.where((x) => x.made).length;
  final losers = all.length - winners;
  if (b.dash) {
    final v = kind == RoundKind.over ? 25 : 33;
    return b.made ? v : -v;
  }
  final bonus = b.call || b.withCall;
  if (b.made) {
    var s = b.tricks + 10;
    if (bonus) s += 10;
    if (winners == 1) s += 10;
    if (b.risk) s += 10;
    return s;
  }
  var s = -(b.tricks - b.bid).abs();
  if (bonus) s -= 10;
  if (losers == 1) s -= 10;
  if (b.risk) s -= 10;
  return s;
}

/// يحسب نقاط كل الجولات مع قاعدة "خسر الجميع":
/// إذا خسر الجميع تُضاعف الجولة التالية ×2، وإذا تكرر تُلغى الجولة والتالية ×4.
List<RoundResult> scoreRounds(List<List<Bid>> rounds) {
  final out = <RoundResult>[];
  var m = 1;
  for (final r in rounds) {
    final kind = kindOf(r);
    final allFailed = r.every((b) => !b.made);
    final cancelled = allFailed && m >= 2;
    final scores = [for (final b in r) cancelled ? 0 : playerScore(b, r, kind) * m];
    out.add(RoundResult(scores, m, cancelled, allFailed));
    if (allFailed) {
      m = m >= 2 ? 4 : 2;
    } else {
      m = 1;
    }
  }
  return out;
}

List<int> totals(List<RoundResult> results, int players) {
  final t = List<int>.filled(players, 0);
  for (final r in results) {
    for (var i = 0; i < players; i++) {
      t[i] += r.scores[i];
    }
  }
  return t;
}

class Game {
  Game({required this.players, List<List<Bid>>? rounds, this.maxRounds = defaultRounds, DateTime? started})
      : rounds = rounds ?? [],
        started = started ?? DateTime.now();

  final List<String> players;
  final List<List<Bid>> rounds;
  final int maxRounds;
  final DateTime started;

  bool get finished => rounds.length >= maxRounds;

  Map<String, dynamic> toJson() => {
        'p': players,
        'm': maxRounds,
        's': started.toIso8601String(),
        'r': [for (final r in rounds) [for (final b in r) b.toJson()]],
      };

  factory Game.fromJson(Map<String, dynamic> j) => Game(
        players: (j['p'] as List).cast<String>(),
        maxRounds: j['m'] as int? ?? defaultRounds,
        started: DateTime.tryParse(j['s'] as String? ?? ''),
        rounds: [
          for (final r in (j['r'] as List? ?? []))
            [for (final b in (r as List)) Bid.fromJson((b as Map).cast<String, dynamic>())]
        ],
      );
}
