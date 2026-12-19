import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../baloot.dart';
import '../config.dart';
import 'hand_sheet.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  LocalStore get s => widget.store;
  late Game? _game = _load();
  late final _a = TextEditingController(text: s.getString('name0') ?? 'لنا');
  late final _b = TextEditingController(text: s.getString('name1') ?? 'لهم');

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
    final list = s.readList('history')..removeWhere((e) => e['id'] == g.id);
    list.insert(0, g.toJson());
    await s.writeList('history', list.take(100).toList());
  }

  void _start() {
    final a = _a.text.trim().isEmpty ? 'لنا' : _a.text.trim();
    final b = _b.text.trim().isEmpty ? 'لهم' : _b.text.trim();
    s.setString('name0', a);
    s.setString('name1', b);
    setState(() => _game = Game(names: [a, b]));
    _save();
  }

  Future<void> _addHand() async {
    final g = _game!;
    final r = await showHandSheet(context, g.names);
    if (r == null) return;
    setState(() {
      g.rounds.add(Round(r.$1, r.$2, note: r.$3));
      if (r.$4 != null) g.gahwaWinner = r.$4;
    });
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
        title: Text('${g.names[w]} فاز بالصكة!'),
        content: Text(g.gahwaWinner != null ? 'فاز بالقهوة.' : '${g.totals[w]} مقابل ${g.totals[1 - w]}.', textAlign: TextAlign.center),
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

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      appBar: AppBar(
        title: const Text('حاسبة البلوت'),
        actions: [
          IconButton(
            tooltip: 'الصكات السابقة',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryPage(store: s))),
          ),
          SettingsButton(config: appConfig),
        ],
      ),
      floatingActionButton: _game == null || _game!.finished
          ? null
          : FloatingActionButton.extended(onPressed: _addHand, icon: const Icon(Icons.add_rounded), label: const Text('جولة')),
      body: _game == null ? _setup() : _gameView(_game!),
    );
  }

  Widget _setup() {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(child: appConfig.mark(56)),
        const SizedBox(height: 8),
        Text('صكة جديدة', textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('إلى 152 نقطة', textAlign: TextAlign.center, style: t.bodyMedium),
        const SizedBox(height: 20),
        TextField(controller: _a, decoration: const InputDecoration(labelText: 'الفريق الأول', prefixIcon: Icon(Icons.group_rounded))),
        const SizedBox(height: 12),
        TextField(controller: _b, decoration: const InputDecoration(labelText: 'الفريق الثاني', prefixIcon: Icon(Icons.group_outlined))),
        const SizedBox(height: 20),
        FilledButton.icon(onPressed: _start, icon: const Icon(Icons.play_arrow_rounded), label: const Text('ابدأ اللعب')),
      ],
    );
  }

  Widget _gameView(Game g) {
    final t = Theme.of(context).textTheme;
    final tot = g.totals;
    Widget score(int i) => Expanded(
          child: Column(
            children: [
              Text(g.names[i], maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              Text('${tot[i]}', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: (tot[i] / g.target).clamp(0.0, 1.0), minHeight: 6, backgroundColor: Colors.white24, color: Brand.gold),
              ),
              const SizedBox(height: 4),
              Text(g.series[i] > 0 ? 'صكات: ${g.series[i]}' : 'باقي ${(g.target - tot[i]).clamp(0, g.target)}', style: const TextStyle(fontSize: 12)),
            ],
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        HeroCard(
          color: feltDark,
          child: Row(children: [score(0), Container(width: 1, height: 90, color: Colors.white24), score(1)]),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: g.rounds.isEmpty
                    ? null
                    : () async {
                        setState(() {
                          g.rounds.removeLast();
                          g.gahwaWinner = null;
                        });
                        await _save();
                      },
                icon: const Icon(Icons.undo_rounded),
                label: const Text('تراجع'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => SharePlus.instance.share(ShareParams(text: g.summary())),
                icon: const Icon(Icons.share_rounded),
                label: const Text('شارك'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  if (!await confirmDialog(context, title: 'إنهاء هذه الصكة؟', message: 'نحفظها في السجل.')) return;
                  await _archive(g);
                  setState(() => _game = null);
                  await _save();
                },
                icon: const Icon(Icons.stop_rounded),
                label: const Text('إنهاء'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (g.rounds.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text('اضغط «جولة» بعد كل يد لتسجيل النقاط.', textAlign: TextAlign.center, style: t.bodyMedium),
          )
        else ...[
          SectionTitle('الجولات (${g.rounds.length})'),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  child: Row(children: [
                    SizedBox(width: 30, child: Text('#', style: t.labelMedium)),
                    Expanded(child: Text(g.names[0], textAlign: TextAlign.center, style: t.labelLarge)),
                    Expanded(child: Text(g.names[1], textAlign: TextAlign.center, style: t.labelLarge)),
                    Expanded(flex: 2, child: Text('النوع', textAlign: TextAlign.center, style: t.labelMedium)),
                  ]),
                ),
                for (var i = g.rounds.length - 1; i >= 0; i--)
                  Container(
                    color: i.isOdd ? Brand.background : null,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    child: Row(children: [
                      SizedBox(width: 30, child: Text('${i + 1}', style: t.bodySmall)),
                      Expanded(child: Text('${g.rounds[i].a}', textAlign: TextAlign.center, style: t.titleMedium)),
                      Expanded(child: Text('${g.rounds[i].b}', textAlign: TextAlign.center, style: t.titleMedium)),
                      Expanded(flex: 2, child: Text(g.rounds[i].note, textAlign: TextAlign.center, style: t.bodySmall)),
                    ]),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
