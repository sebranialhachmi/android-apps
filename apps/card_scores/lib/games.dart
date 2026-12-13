/// قوانين الألعاب والحساب. هذا الملف لا يعتمد على الواجهة، فيسهل اختباره.
library;

enum PlayMode { teams, players }

enum WinRule {
  /// أول من يصل إلى الحد أو يتجاوزه وهو الأعلى يفوز (بلوت، طرنيب، كوت، دومينو).
  highestToTarget,

  /// بعد عدد جولات محدد، الأعلى مجموعًا يفوز (تركس، إستميشن).
  highestAfterRounds,

  /// بعد عدد جولات محدد، الأقل مجموعًا يفوز (هاند، سكرو).
  lowestAfterRounds,

  /// من يصل إلى الحد يخرج، وآخر من يبقى يفوز (كونكان).
  eliminationAt,
}

class GamePreset {
  const GamePreset({
    required this.id,
    required this.name,
    required this.region,
    required this.rule,
    required this.limit,
    this.limitOptions = const [],
    this.modes = const [PlayMode.teams],
    this.defaultPlayers = 4,
    this.quickValues = const [],
    this.hint,
  });

  final String id;
  final String name;

  /// وصف قصير يظهر تحت اسم اللعبة.
  final String region;
  final WinRule rule;

  /// الحد: نقاط الهدف أو عدد الجولات حسب [rule].
  final int limit;
  final List<int> limitOptions;
  final List<PlayMode> modes;
  final int defaultPlayers;

  /// أزرار سريعة لإدخال القيم الشائعة في هذه اللعبة.
  final List<int> quickValues;
  final String? hint;

  bool get usesRounds =>
      rule == WinRule.highestAfterRounds || rule == WinRule.lowestAfterRounds;
}

/// الإعدادات الجاهزة. كلها قابلة للتعديل قبل بدء الصكة، لأن القوانين تختلف
/// من بلد لآخر ومن مجلس لآخر.
const presets = <GamePreset>[
  GamePreset(
    id: 'baloot',
    name: 'بلوت',
    region: 'السعودية والخليج',
    rule: WinRule.highestToTarget,
    limit: 152,
    limitOptions: [152],
    quickValues: [16, 26, 32, 44, 52],
  ),
  GamePreset(
    id: 'tarneeb',
    name: 'طرنيب',
    region: 'الشام ومصر',
    rule: WinRule.highestToTarget,
    limit: 41,
    limitOptions: [31, 41, 61],
    quickValues: [7, 8, 9, 10, 13, -7, -8],
  ),
  GamePreset(
    id: 'kout',
    name: 'كوت',
    region: 'الكويت والخليج',
    rule: WinRule.highestToTarget,
    limit: 31,
    limitOptions: [31, 41, 51],
    quickValues: [5, 6, 7, 8, 10, 20],
  ),
  GamePreset(
    id: 'domino',
    name: 'دومينو',
    region: 'فردي أو فرق',
    rule: WinRule.highestToTarget,
    limit: 101,
    limitOptions: [101, 151, 201],
    modes: [PlayMode.teams, PlayMode.players],
    quickValues: [5, 10, 15, 20, 25, 30],
  ),
  GamePreset(
    id: 'hand',
    name: 'هاند',
    region: 'الأقل يفوز',
    rule: WinRule.lowestAfterRounds,
    limit: 5,
    limitOptions: [5, 7],
    modes: [PlayMode.players, PlayMode.teams],
    quickValues: [-30, -60, 30, 60, 100, 200],
    hint: 'الأقل مجموعًا بعد آخر جولة هو الفائز.',
  ),
  GamePreset(
    id: 'konkan',
    name: 'كونكان',
    region: 'من يصل الحد يخرج',
    rule: WinRule.eliminationAt,
    limit: 101,
    limitOptions: [101, 151, 201],
    modes: [PlayMode.players],
    quickValues: [10, 20, 50, 100],
    hint: 'كل لاعب يصل إلى الحد يخرج، وآخر من يبقى يفوز.',
  ),
  GamePreset(
    id: 'trix',
    name: 'تركس',
    region: 'العراق والشام والخليج',
    rule: WinRule.highestAfterRounds,
    limit: 20,
    limitOptions: [20],
    modes: [PlayMode.players, PlayMode.teams],
    quickValues: [-25, -50, -75, -15, 50, 100, 150, 200],
    hint: '4 ممالك × 5 عقود = 20 جولة. الأعلى في النهاية يفوز.',
  ),
  GamePreset(
    id: 'estimation',
    name: 'إستيميشن',
    region: 'مصر والسعودية',
    rule: WinRule.highestAfterRounds,
    limit: 18,
    limitOptions: [13, 18],
    modes: [PlayMode.players],
    quickValues: [10, 11, 12, 13, -1, -2, -3],
  ),
  GamePreset(
    id: 'screw',
    name: 'سكرو',
    region: 'مصر والخليج',
    rule: WinRule.lowestAfterRounds,
    limit: 5,
    limitOptions: [5],
    modes: [PlayMode.players],
    quickValues: [0, 5, 10, 20, 25, 50],
    hint: 'الأقل مجموعًا بعد آخر جولة هو الفائز.',
  ),
  GamePreset(
    id: 'custom',
    name: 'لعبة أخرى',
    region: 'اختر القوانين بنفسك',
    rule: WinRule.highestToTarget,
    limit: 100,
    limitOptions: [50, 100, 200],
    modes: [PlayMode.teams, PlayMode.players],
  ),
];

GamePreset presetById(String id) =>
    presets.firstWhere((p) => p.id == id, orElse: () => presets.last);

String ruleLabel(WinRule rule, int limit) => switch (rule) {
      WinRule.highestToTarget => 'الفوز عند $limit',
      WinRule.highestAfterRounds => '$limit جولة، الأعلى يفوز',
      WinRule.lowestAfterRounds => '$limit جولات، الأقل يفوز',
      WinRule.eliminationAt => 'الخروج عند $limit',
    };

/// صكة واحدة (مباراة) من أولها إلى الفائز.
class Match {
  Match({
    required this.id,
    required this.presetId,
    required this.mode,
    required this.rule,
    required this.limit,
    required this.names,
    List<List<int>>? rounds,
    List<int>? seriesWins,
    DateTime? startedAt,
    this.finishedAt,
  })  : rounds = rounds ?? [],
        seriesWins = seriesWins ?? List.filled(names.length, 0),
        startedAt = startedAt ?? DateTime.now();

  final String id;
  final String presetId;
  final PlayMode mode;
  final WinRule rule;
  final int limit;
  final List<String> names;
  final List<List<int>> rounds;

  /// عدد الصكات التي فاز بها كل طرف في هذه الجلسة (تنتقل للصكة التالية).
  final List<int> seriesWins;
  final DateTime startedAt;
  DateTime? finishedAt;

  int get sides => names.length;

  List<int> get totals {
    final t = List<int>.filled(sides, 0);
    for (final r in rounds) {
      for (var i = 0; i < sides && i < r.length; i++) {
        t[i] += r[i];
      }
    }
    return t;
  }

  /// الأطراف التي خرجت (في الكونكان فقط).
  Set<int> get eliminated {
    if (rule != WinRule.eliminationAt) return {};
    final t = totals;
    return {
      for (var i = 0; i < sides; i++)
        if (t[i] >= limit) i,
    };
  }

  /// رقم الفائز، أو null إذا لم تنته الصكة بعد أو كان هناك تعادل على الصدارة.
  int? get winner {
    final t = totals;
    if (rounds.isEmpty) return null;
    switch (rule) {
      case WinRule.highestToTarget:
        if (!t.any((v) => v >= limit)) return null;
        return _uniqueBest(t, higher: true);
      case WinRule.highestAfterRounds:
        if (rounds.length < limit) return null;
        return _uniqueBest(t, higher: true);
      case WinRule.lowestAfterRounds:
        if (rounds.length < limit) return null;
        return _uniqueBest(t, higher: false);
      case WinRule.eliminationAt:
        final out = eliminated;
        final remaining = [
          for (var i = 0; i < sides; i++)
            if (!out.contains(i)) i,
        ];
        if (remaining.length == 1) return remaining.first;
        if (remaining.isEmpty) {
          // خرج الجميع في نفس الجولة: الأقل مجموعًا يفوز.
          return _uniqueBest(t, higher: false);
        }
        return null;
    }
  }

  /// صحيح إذا وصل شرط النهاية لكن هناك تعادل في الصدارة (نحتاج جولة فاصلة).
  bool get isTieBreakNeeded {
    if (winner != null || rounds.isEmpty) return false;
    final t = totals;
    return switch (rule) {
      WinRule.highestToTarget => t.any((v) => v >= limit),
      WinRule.highestAfterRounds ||
      WinRule.lowestAfterRounds =>
        rounds.length >= limit,
      WinRule.eliminationAt => eliminated.length == sides,
    };
  }

  bool get isFinished => winner != null;

  /// ترتيب الأطراف من الأفضل للأسوأ حسب قانون اللعبة.
  List<int> get ranking {
    final t = totals;
    final idx = List<int>.generate(sides, (i) => i);
    final lowerBetter =
        rule == WinRule.lowestAfterRounds || rule == WinRule.eliminationAt;
    idx.sort((a, b) => lowerBetter ? t[a].compareTo(t[b]) : t[b].compareTo(t[a]));
    return idx;
  }

  /// كم بقي للفوز أو للخروج أو كم جولة بقيت، لعرضه تحت المجموع.
  String progressLabel() {
    return switch (rule) {
      WinRule.highestToTarget || WinRule.eliminationAt =>
        'الحد $limit',
      WinRule.highestAfterRounds || WinRule.lowestAfterRounds =>
        'الجولة ${rounds.length} من $limit',
    };
  }

  static int? _uniqueBest(List<int> t, {required bool higher}) {
    var best = 0;
    for (var i = 1; i < t.length; i++) {
      if (higher ? t[i] > t[best] : t[i] < t[best]) best = i;
    }
    final count = t.where((v) => v == t[best]).length;
    return count == 1 ? best : null;
  }

  /// صكة جديدة بنفس اللاعبين والقوانين، مع تسجيل فوز الفائز الحالي.
  Match rematch(String newId) {
    final wins = List<int>.from(seriesWins);
    final w = winner;
    if (w != null) wins[w]++;
    return Match(
      id: newId,
      presetId: presetId,
      mode: mode,
      rule: rule,
      limit: limit,
      names: List.of(names),
      seriesWins: wins,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'preset': presetId,
        'mode': mode.name,
        'rule': rule.name,
        'limit': limit,
        'names': names,
        'rounds': rounds,
        'series': seriesWins,
        'start': startedAt.toIso8601String(),
        'end': finishedAt?.toIso8601String(),
      };

  static Match fromJson(Map<String, dynamic> j) {
    final names = (j['names'] as List).map((e) => e.toString()).toList();
    return Match(
      id: j['id'].toString(),
      presetId: j['preset'].toString(),
      mode: PlayMode.values.byName(j['mode'] as String),
      rule: WinRule.values.byName(j['rule'] as String),
      limit: (j['limit'] as num).toInt(),
      names: names,
      rounds: (j['rounds'] as List)
          .map((r) => (r as List).map((v) => (v as num).toInt()).toList())
          .toList(),
      seriesWins: (j['series'] as List?)
              ?.map((v) => (v as num).toInt())
              .toList() ??
          List.filled(names.length, 0),
      startedAt: DateTime.tryParse(j['start']?.toString() ?? ''),
      finishedAt: DateTime.tryParse(j['end']?.toString() ?? ''),
    );
  }
}
