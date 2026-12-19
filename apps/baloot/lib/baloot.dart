/// قوانين حساب البلوت (حسب القواعد السعودية الشائعة). لا يعتمد على الواجهة.
library;

enum Mode { sun, hokum }

/// المضاعفة: عادي، دبل، ثري، فور (الثري والفور في الحكم فقط)، قهوة تنهي الصكة.
enum Double { none, double, triple, four, gahwa }

/// المشاريع.
enum Project { sira, fifty, hundred, fourHundred, baloot }

const projectNames = {
  Project.sira: 'سرا',
  Project.fifty: 'خمسين',
  Project.hundred: 'مية',
  Project.fourHundred: 'أربعمية',
  Project.baloot: 'بلوت',
};

/// قيمة المشروع بالنقاط (قبل المضاعفة).
int projectValue(Project p, Mode m) => switch (p) {
      Project.sira => m == Mode.sun ? 4 : 2,
      Project.fifty => m == Mode.sun ? 10 : 5,
      Project.hundred => m == Mode.sun ? 20 : 10,
      Project.fourHundred => m == Mode.sun ? 40 : 0,
      Project.baloot => m == Mode.hokum ? 2 : 0,
    };

bool projectAllowed(Project p, Mode m) => projectValue(p, m) > 0;

/// مجموع نقاط الأكلات في الجولة: صن 26، حكم 16.
int handTotal(Mode m) => m == Mode.sun ? 26 : 16;

int multiplier(Double d) => switch (d) {
      Double.none => 1,
      Double.double => 2,
      Double.triple => 3,
      Double.four => 4,
      Double.gahwa => 1,
    };

/// مدخلات الجولة.
class HandInput {
  HandInput({
    this.mode = Mode.sun,
    this.dbl = Double.none,
    this.buyer = 0,
    this.points0 = 0,
    List<Project>? projects0,
    List<Project>? projects1,
    this.kaboot,
    this.tieWinner,
  })  : projects0 = projects0 ?? [],
        projects1 = projects1 ?? [];

  Mode mode;
  Double dbl;

  /// الفريق المشتري (0 أو 1).
  int buyer;

  /// نقاط أكلات الفريق الأول (0..handTotal)، والثاني يأخذ الباقي.
  int points0;
  List<Project> projects0;
  List<Project> projects1;

  /// الفريق الذي أخذ كل الأكلات (كبوت)، أو null.
  int? kaboot;

  /// عند التعادل: الفائز الذي يختاره اللاعبون.
  int? tieWinner;

  int get points1 => handTotal(mode) - points0;
}

class HandResult {
  const HandResult(this.score0, this.score1, {this.winner, this.tie = false, this.gahwaWinner, required this.note});
  final int score0;
  final int score1;

  /// الفريق الذي كسب الجولة (للدبل وما فوقه وخسارة المشتري).
  final int? winner;

  /// تعادل يحتاج اختيار الفائز.
  final bool tie;

  /// القهوة: هذا الفريق يكسب الصكة كلها.
  final int? gahwaWinner;
  final String note;
}

int _sumProjects(List<Project> ps, Mode m, {required bool doubled}) {
  var s = 0;
  for (final p in ps) {
    final v = projectValue(p, m);
    // البلوت يبقى 2 دائمًا، وبقية المشاريع تتضاعف مرة واحدة فقط عند المضاعفة.
    s += p == Project.baloot ? v : (doubled ? v * 2 : v);
  }
  return s;
}

HandResult scoreHand(HandInput h) {
  final m = h.mode;
  var d = h.dbl;
  if (m == Mode.sun && (d == Double.triple || d == Double.four)) d = Double.double;
  final doubled = d != Double.none;
  final pr0 = _sumProjects(h.projects0, m, doubled: doubled);
  final pr1 = _sumProjects(h.projects1, m, doubled: doubled);

  // الكبوت: فريق أخذ كل الأكلات.
  if (h.kaboot != null) {
    final k = h.kaboot!;
    final base = (m == Mode.sun ? 44 : 25) * (d == Double.gahwa ? 1 : multiplier(d));
    final own = k == 0 ? pr0 : pr1;
    final total = base + own;
    return HandResult(k == 0 ? total : 0, k == 1 ? total : 0,
        winner: k, gahwaWinner: d == Double.gahwa ? k : null, note: 'كبوت');
  }

  final t = handTotal(m);
  final p0 = h.points0.clamp(0, t), p1 = t - p0;
  final s0 = p0 + pr0, s1 = p1 + pr1;
  final buyer = h.buyer, other = 1 - buyer;
  final buyerScore = buyer == 0 ? s0 : s1, otherScore = buyer == 0 ? s1 : s0;

  int? win;
  if (buyerScore > otherScore) {
    win = buyer;
  } else if (buyerScore < otherScore) {
    win = other;
  } else {
    win = h.tieWinner;
  }
  if (win == null) return HandResult(0, 0, tie: true, note: 'تعادل: اختر الفائز');

  final everything = t * multiplier(d) + pr0 + pr1;
  if (d == Double.gahwa) {
    return HandResult(win == 0 ? everything : 0, win == 1 ? everything : 0, winner: win, gahwaWinner: win, note: 'قهوة');
  }
  if (doubled) {
    return HandResult(win == 0 ? everything : 0, win == 1 ? everything : 0, winner: win, note: _dblName(d));
  }
  if (win == buyer) {
    // المشتري كسب: كل فريق يأخذ نقاطه.
    return HandResult(s0, s1, winner: buyer, note: 'كسب المشتري');
  }
  // المشتري خسر: الخصم يأخذ كل شيء.
  return HandResult(other == 0 ? everything : 0, other == 1 ? everything : 0, winner: other, note: 'خسر المشتري');
}

String _dblName(Double d) => switch (d) {
      Double.double => 'دبل',
      Double.triple => 'ثري',
      Double.four => 'فور',
      Double.gahwa => 'قهوة',
      Double.none => '',
    };

String doubleName(Double d) => d == Double.none ? 'عادي' : _dblName(d);

/// جولة محفوظة في الصكة.
class Round {
  Round(this.a, this.b, {this.note = '', DateTime? at}) : at = at ?? DateTime.now();
  final int a;
  final int b;
  final String note;
  final DateTime at;

  Map<String, dynamic> toJson() => {'a': a, 'b': b, 'n': note, 'at': at.toIso8601String()};
  factory Round.fromJson(Map<String, dynamic> j) =>
      Round((j['a'] as num).toInt(), (j['b'] as num).toInt(), note: j['n'] as String? ?? '', at: DateTime.tryParse(j['at']?.toString() ?? ''));
}

class Game {
  Game({String? id, required this.names, this.target = 152, List<Round>? rounds, List<int>? series, this.gahwaWinner, DateTime? startedAt})
      : id = id ?? '${DateTime.now().microsecondsSinceEpoch}',
        rounds = rounds ?? [],
        series = series ?? [0, 0],
        startedAt = startedAt ?? DateTime.now();

  final String id;
  final List<String> names;
  final int target;
  final List<Round> rounds;
  final List<int> series;
  int? gahwaWinner;
  final DateTime startedAt;

  List<int> get totals => [rounds.fold(0, (s, r) => s + r.a), rounds.fold(0, (s, r) => s + r.b)];

  /// الفائز: القهوة، أو من وصل 152 وهو الأعلى. التعادل فوق الحد يعني جولة أخرى.
  int? get winner {
    if (gahwaWinner != null) return gahwaWinner;
    final t = totals;
    if (t[0] < target && t[1] < target) return null;
    if (t[0] == t[1]) return null;
    return t[0] > t[1] ? 0 : 1;
  }

  bool get finished => winner != null;

  Game rematch() {
    final s = List<int>.from(series);
    final w = winner;
    if (w != null) s[w]++;
    return Game(names: List.of(names), target: target, series: s);
  }

  String summary() {
    final t = totals;
    final b = StringBuffer('نتيجة البلوت\n${names[0]}: ${t[0]}\n${names[1]}: ${t[1]}\n');
    if (series.any((e) => e > 0)) b.writeln('الصكات: ${names[0]} ${series[0]} - ${series[1]} ${names[1]}');
    final w = winner;
    if (w != null) b.writeln('الفائز: ${names[w]}');
    return b.toString();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'n': names,
        't': target,
        'r': rounds.map((e) => e.toJson()).toList(),
        's': series,
        'g': gahwaWinner,
        'start': startedAt.toIso8601String(),
      };

  factory Game.fromJson(Map<String, dynamic> j) => Game(
        id: j['id'] as String?,
        names: (j['n'] as List).map((e) => e.toString()).toList(),
        target: (j['t'] as num?)?.toInt() ?? 152,
        rounds: [for (final r in (j['r'] as List? ?? const [])) Round.fromJson(Map<String, dynamic>.from(r as Map))],
        series: (j['s'] as List?)?.map((e) => (e as num).toInt()).toList() ?? [0, 0],
        gahwaWinner: (j['g'] as num?)?.toInt(),
        startedAt: DateTime.tryParse(j['start']?.toString() ?? ''),
      );
}
