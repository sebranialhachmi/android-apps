import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../domino.dart';
import 'history_page.dart';
import 'round_sheet.dart';
import 'tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  LocalStore get s => widget.store;
  late Game? _game = _load();
  late bool _round5 = s.getBool('round5');

  Game? _load() {
    final m = s.readMap('current');
    if (m == null) return null;
    try {
      return Game.fromJson(m);
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() => s.writeMap('current', _game?.toJson());

  Future<void> _archive(Game g) async {
    if (g.rounds.isEmpty) return;
    g.finishedAt ??= DateTime.now();
    final list = s.readList('history')..removeWhere((e) => e['id'] == g.id);
    list.insert(0, g.toJson());
    await s.writeList('history', list.take(100).toList());
  }

  Future<void> _addRound(int side) async {
    final g = _game!;
    final r = await showRoundSheet(context, g, winner: side, roundFive: _round5);
    if (r == null) return;
    setState(() => g.rounds.add(r));
    await _save();
    final w = g.winner;
    if (w != null && mounted) {
      await _archive(g);
      if (!mounted) return;
      AdsService.instance.showInterstitialAtBreak();
      await _winDialog(w);
    }
  }

  Future<void> _winDialog(int w) async {
    final g = _game!;
    final again = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.emoji_events_rounded, size: 48, color: Brand.gold),
        title: Text('${g.names[w]} فاز!'),
        content: Text('وصل إلى ${g.totals[w]} من ${g.target}.', textAlign: TextAlign.center),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لعبة جديدة')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('صكة ثانية')),
        ],
      ),
    );
    if (again == true) {
      setState(() => _game = g.rematch());
    } else if (again == false) {
      setState(() => _game = null);
    }
    await _save();
  }

  Future<void> _editRound(int i) async {
    final g = _game!;
    final r = await showRoundSheet(context, g, edit: g.rounds[i], roundFive: _round5);
    if (r == null) return;
    setState(() => g.rounds[i] = r);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final g = _game;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.name),
        actions: [
          IconButton(
            tooltip: 'الصكات السابقة',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryPage(store: s))),
          ),
          SettingsButton(config: appConfig),
        ],
      ),
      body: g == null
          ? SetupView(
              store: s,
              round5: _round5,
              onRound5: (v) {
                setState(() => _round5 = v);
                s.setBool('round5', v);
              },
              onStart: (game) {
                setState(() => _game = game);
                _save();
              },
            )
          : _GameView(
              game: g,
              onAdd: _addRound,
              onEdit: _editRound,
              onUndo: () {
                setState(() => g.rounds.removeLast());
                _save();
              },
              onEnd: () async {
                final ok = await confirmDialog(context, title: 'إنهاء هذه الصكة؟', message: 'تُحفظ في الصكات السابقة.', confirmText: 'إنهاء');
                if (!ok) return;
                await _archive(g);
                setState(() => _game = null);
                await _save();
              },
              onWinner: g.winner == null ? null : () => _winDialog(g.winner!),
            ),
    );
  }
}

class _GameView extends StatelessWidget {
  const _GameView({required this.game, required this.onAdd, required this.onEdit, required this.onUndo, required this.onEnd, this.onWinner});
  final Game game;
  final ValueChanged<int> onAdd;
  final ValueChanged<int> onEdit;
  final VoidCallback onUndo;
  final VoidCallback onEnd;
  final VoidCallback? onWinner;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final g = game;
    final totals = g.totals;
    final leader = g.leader;
    final two = g.sides == 2;
    final cards = [
      for (var i = 0; i < g.sides; i++)
        _ScoreCard(
          name: g.names[i],
          total: totals[i],
          target: g.target,
          wins: g.series[i],
          leading: leader == i,
          won: g.winner == i,
          big: two,
          onAdd: g.finished ? null : () => onAdd(i),
        ),
    ];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      if (two)
        Row(children: [Expanded(child: cards[0]), const SizedBox(width: 10), Expanded(child: cards[1])])
      else
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: .95,
          children: cards,
        ),
      const SizedBox(height: 10),
      Text('اللعب إلى ${g.target} · ${g.rounds.length} جولة', textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: Brand.inkSoft)),
      if (onWinner != null) ...[
        const SizedBox(height: 10),
        FilledButton.icon(onPressed: onWinner, icon: const Icon(Icons.emoji_events_rounded), label: const Text('الفائز وصكة جديدة')),
      ],
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: g.rounds.isEmpty || g.finished ? null : onUndo,
            icon: const Icon(Icons.undo_rounded),
            label: const Text('تراجع'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => SharePlus.instance.share(ShareParams(text: g.summary(appConfig.name))),
            icon: const Icon(Icons.share_rounded),
            label: const Text('مشاركة'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(onPressed: onEnd, icon: const Icon(Icons.flag_rounded), label: const Text('إنهاء')),
        ),
      ]),
      const SizedBox(height: 18),
      if (g.rounds.isNotEmpty) ...[
        const SectionTitle('الجولات'),
        const SizedBox(height: 8),
        for (var i = g.rounds.length - 1; i >= 0; i--)
          Card(
            child: ListTile(
              onTap: () => onEdit(i),
              leading: CircleAvatar(
                backgroundColor: Brand.mint,
                foregroundColor: Brand.greenDeep,
                child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              title: Text(g.names[g.rounds[i].winner.clamp(0, g.sides - 1)], style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: g.rounds[i].blocked ? const Text('قفلة') : null,
              trailing: Text('+${g.rounds[i].points}', style: t.titleLarge?.copyWith(color: Brand.green, fontWeight: FontWeight.w800)),
            ),
          ),
      ] else
        const EmptyState(icon: Icons.casino_rounded, title: 'ابدأ الجولة الأولى', subtitle: 'اضغط "+ نقاط" تحت الطرف اللي فاز بالجولة.'),
    ]);
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.name,
    required this.total,
    required this.target,
    required this.wins,
    required this.leading,
    required this.won,
    required this.big,
    this.onAdd,
  });
  final String name;
  final int total, target, wins;
  final bool leading, won, big;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return HeroCard(
      color: won ? Brand.green : dominoBlack,
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (leading || won) Icon(won ? Icons.emoji_events_rounded : Icons.trending_up_rounded, size: 18, color: Brand.gold),
          if (leading || won) const SizedBox(width: 4),
          Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.titleMedium?.copyWith(color: Colors.white))),
          if (wins > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Brand.gold, borderRadius: BorderRadius.circular(10)),
              child: Text('$wins', style: const TextStyle(color: dominoBlack, fontWeight: FontWeight.w800)),
            ),
        ]),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$total', style: (big ? t.displayLarge : t.displaySmall)?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (total / target).clamp(0, 1).toDouble(),
            minHeight: 6,
            color: Brand.green.computeLuminance() > .5 ? Colors.white : const Color(0xFFFF6B6B),
            backgroundColor: Colors.white12,
          ),
        ),
        const SizedBox(height: 4),
        Text(won ? 'الفائز' : 'باقي ${(target - total).clamp(0, target)}', textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: Colors.white70)),
        const SizedBox(height: 8),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: Brand.green, minimumSize: const Size(0, 44)),
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded),
          label: const Text('نقاط'),
        ),
      ]),
    );
  }
}

/// إعداد لعبة جديدة.
class SetupView extends StatefulWidget {
  const SetupView({super.key, required this.store, required this.onStart, required this.round5, required this.onRound5});
  final LocalStore store;
  final ValueChanged<Game> onStart;
  final bool round5;
  final ValueChanged<bool> onRound5;

  @override
  State<SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends State<SetupView> {
  // 0 = فريقان، 2/3/4 = لاعبون
  late int _mode = widget.store.getInt('mode', fallback: 0);
  late int _target = () {
    // الحدود القديمة (101، 151…) تصير 100، 150…
    final v = widget.store.getInt('target', fallback: 100);
    return const [51, 101, 151, 201, 301].contains(v) ? v - 1 : v;
  }();
  late final List<TextEditingController> _names = [
    for (var i = 0; i < 4; i++) TextEditingController(text: widget.store.getString('name$i') ?? ''),
  ];
  final _custom = TextEditingController();

  int get _count => _mode == 0 ? 2 : _mode;

  String _default(int i) => _mode == 0 ? (i == 0 ? 'نحن' : 'هم') : 'لاعب ${i + 1}';

  void _start() {
    final names = [
      for (var i = 0; i < _count; i++) _names[i].text.trim().isEmpty ? _default(i) : _names[i].text.trim(),
    ];
    for (var i = 0; i < _count; i++) {
      widget.store.setString('name$i', _names[i].text.trim());
    }
    widget.store.setInt('mode', _mode);
    widget.store.setInt('target', _target);
    widget.onStart(Game(names: names, target: _target, teams: _mode == 0));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
      HeroCard(
        color: dominoBlack,
        child: Row(children: [
          const DominoTile(a: 6, b: 6, size: 30),
          const SizedBox(width: 6),
          const DominoTile(a: 5, b: 3, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('لعبة جديدة', style: t.titleLarge?.copyWith(color: Colors.white)),
              const SizedBox(height: 4),
              Text('اختر اللاعبين والحد، وابدأ.', style: t.bodyMedium?.copyWith(color: Colors.white70)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 18),
      const SectionTitle('اللاعبون'),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (v, label) in [(0, 'فريقان'), (2, 'لاعبان'), (3, '3 لاعبين'), (4, '4 لاعبين')])
          ChoiceChip(label: Text(label), selected: _mode == v, onSelected: (_) => setState(() => _mode = v)),
      ]),
      const SizedBox(height: 12),
      for (var i = 0; i < _count; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextField(
            controller: _names[i],
            decoration: InputDecoration(
              labelText: _mode == 0 ? 'الفريق ${i + 1}' : 'اللاعب ${i + 1}',
              hintText: _default(i),
              prefixIcon: Icon(_mode == 0 ? Icons.groups_rounded : Icons.person_rounded),
            ),
          ),
        ),
      const SizedBox(height: 10),
      const SectionTitle('الحد للفوز'),
      const SizedBox(height: 8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final v in [50, 100, 150, 200, 300]) ChoiceChip(label: Text('$v'), selected: _target == v, onSelected: (_) => setState(() => _target = v)),
        ActionChip(
          avatar: const Icon(Icons.edit_rounded, size: 18),
          label: Text([50, 100, 150, 200, 300].contains(_target) ? 'رقم آخر' : '$_target'),
          onPressed: () async {
            _custom.text = '';
            final v = await showDialog<int>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('الحد للفوز'),
                content: TextField(controller: _custom, autofocus: true, keyboardType: TextInputType.number),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                  FilledButton(onPressed: () => Navigator.pop(ctx, Fmt.parse(_custom.text)?.round()), child: const Text('تم')),
                ],
              ),
            );
            if (v != null && v > 0) setState(() => _target = v);
          },
        ),
      ]),
      const SizedBox(height: 8),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: widget.round5,
        onChanged: widget.onRound5,
        title: const Text('قرّب نقاط الأحجار لأقرب 5'),
        subtitle: const Text('مثل 23 تصير 25، كما في بعض المجالس'),
      ),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow_rounded), label: const Text('ابدأ اللعب')),
    ]);
  }
}
