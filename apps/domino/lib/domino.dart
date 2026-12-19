/// قوانين حساب الدومينو. لا يعتمد على الواجهة.
library;

import 'package:app_core/app_core.dart';

/// جولة: فاز بها طرف وأخذ نقاطًا.
class Round {
  Round({required this.winner, required this.points, this.blocked = false, DateTime? at}) : at = at ?? DateTime.now();
  int winner;
  int points;

  /// انتهت الجولة بقفلة (لا أحد يقدر يلعب).
  bool blocked;
  final DateTime at;

  Map<String, dynamic> toJson() => {'w': winner, 'p': points, 'b': blocked, 'at': at.toIso8601String()};
  factory Round.fromJson(Map<String, dynamic> j) => Round(
        winner: (j['w'] as num).toInt(),
        points: (j['p'] as num).toInt(),
        blocked: j['b'] == true,
        at: DateTime.tryParse(j['at']?.toString() ?? ''),
      );
}

class Game {
  Game({String? id, required this.names, required this.target, this.teams = true, List<Round>? rounds, List<int>? series, DateTime? startedAt, this.finishedAt})
      : id = id ?? newId(),
        rounds = rounds ?? [],
        series = series ?? List.filled(names.length, 0),
        startedAt = startedAt ?? DateTime.now();

  final String id;
  final List<String> names;
  final int target;
  final bool teams;
  final List<Round> rounds;

  /// عدد الصكات التي فاز بها كل طرف في هذه الجلسة.
  final List<int> series;
  final DateTime startedAt;
  DateTime? finishedAt;

  int get sides => names.length;

  List<int> get totals {
    final t = List<int>.filled(sides, 0);
    for (final r in rounds) {
      if (r.winner >= 0 && r.winner < sides) t[r.winner] += r.points;
    }
    return t;
  }

  /// الفائز: أول من يصل إلى الحد، والأعلى إن وصل أكثر من طرف. null إذا لم تنته أو تعادل في الصدارة.
  int? get winner {
    final t = totals;
    if (!t.any((v) => v >= target)) return null;
    var best = 0;
    for (var i = 1; i < sides; i++) {
      if (t[i] > t[best]) best = i;
    }
    return t.where((v) => v == t[best]).length == 1 ? best : null;
  }

  bool get finished => winner != null;

  /// المتصدر حاليًا (أو null عند التعادل).
  int? get leader {
    final t = totals;
    if (t.every((v) => v == 0)) return null;
    var best = 0;
    for (var i = 1; i < sides; i++) {
      if (t[i] > t[best]) best = i;
    }
    return t.where((v) => v == t[best]).length == 1 ? best : null;
  }

  int remaining(int side) => (target - totals[side]).clamp(0, target);

  /// صكة جديدة بنفس الأسماء والحد، ويُحسب فوز للفائز الحالي.
  Game rematch() {
    final s = List<int>.from(series);
    final w = winner;
    if (w != null) s[w]++;
    return Game(names: List.of(names), target: target, teams: teams, series: s);
  }

  String summary(String appName) {
    final t = totals;
    final b = StringBuffer('🁫 ${tr('نتيجة الدومينو', 'Domino score')}\n');
    final order = List.generate(sides, (i) => i)..sort((a, c) => t[c].compareTo(t[a]));
    for (final i in order) {
      b.writeln('${names[i]}: ${t[i]}${series[i] > 0 ? ' (${series[i]} 🏆)' : ''}');
    }
    final w = winner;
    if (w != null) b.writeln('\nالفائز: ${names[w]} 🎉');
    b.write('\nمن تطبيق $appName');
    return b.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': names,
        't': target,
        'teams': teams,
        'r': rounds.map((e) => e.toJson()).toList(),
        's': series,
        'start': startedAt.toIso8601String(),
        'end': finishedAt?.toIso8601String(),
      };

  factory Game.fromJson(Map<String, dynamic> j) {
    final names = (j['n'] as List).map((e) => e.toString()).toList();
    return Game(
      id: j['id'] as String?,
      names: names,
      target: (j['t'] as num).toInt(),
      teams: j['teams'] != false,
      rounds: [for (final r in (j['r'] as List? ?? const [])) Round.fromJson(Map<String, dynamic>.from(r as Map))],
      series: (j['s'] as List?)?.map((e) => (e as num).toInt()).toList() ?? List.filled(names.length, 0),
      startedAt: DateTime.tryParse(j['start']?.toString() ?? ''),
      finishedAt: DateTime.tryParse(j['end']?.toString() ?? ''),
    );
  }
}

/// حجر دومينو (a|b) من 0 إلى 6، والمجموع 28 حجرًا.
typedef Tile = (int, int);

final allTiles = <Tile>[
  for (var a = 0; a <= 6; a++)
    for (var b = a; b <= 6; b++) (a, b),
];

int pips(Iterable<Tile> tiles) => tiles.fold(0, (s, t) => s + t.$1 + t.$2);

/// تقريب لأقرب 5 (بعض المجالس تحسب هكذا).
int roundTo5(int v) => ((v + 2) ~/ 5) * 5;
