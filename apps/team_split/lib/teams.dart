import 'dart:math' as math;

class Player {
  Player({required this.id, required this.name, this.level = 2, this.present = true});
  final String id;
  String name;

  /// المستوى من 1 إلى 3.
  int level;
  bool present;

  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'l': level, 'p': present};
  factory Player.fromJson(Map<String, dynamic> j) => Player(
        id: j['id'] as String? ?? '',
        name: j['n'] as String? ?? '',
        level: ((j['l'] as num?)?.toInt() ?? 2).clamp(1, 3),
        present: j['p'] as bool? ?? true,
      );
}

const teamNames = ['الفريق الأخضر', 'الفريق الأبيض', 'الفريق الذهبي', 'الفريق الأزرق', 'الفريق الأحمر', 'الفريق الأسود', 'الفريق البرتقالي', 'الفريق البنفسجي'];

int teamLevel(List<Player> t) => t.fold(0, (s, p) => s + p.level);

/// يوزّع اللاعبين على [count] فرق.
/// العشوائي: خلط ثم توزيع بالدور. المتوازن: الأقوى أولًا، وكل لاعب للفريق الأضعف مجموعًا
/// بين الفرق الأقل عددًا، فتتقارب الأعداد والمستويات.
List<List<Player>> splitTeams(List<Player> players, int count, {required bool balanced, required math.Random rnd}) {
  final n = count.clamp(1, players.isEmpty ? 1 : players.length);
  final teams = List.generate(n, (_) => <Player>[]);
  final list = [...players]..shuffle(rnd);
  if (!balanced) {
    for (var i = 0; i < list.length; i++) {
      teams[i % n].add(list[i]);
    }
  } else {
    list.sort((a, b) => b.level.compareTo(a.level));
    for (final p in list) {
      final minSize = teams.map((t) => t.length).reduce(math.min);
      final candidates = teams.where((t) => t.length == minSize).toList();
      final minLevel = candidates.map(teamLevel).reduce(math.min);
      final pick = candidates.where((t) => teamLevel(t) == minLevel).toList();
      pick[rnd.nextInt(pick.length)].add(p);
    }
  }
  teams.shuffle(rnd);
  return teams;
}
