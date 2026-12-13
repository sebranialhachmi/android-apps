import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../scoring.dart';
import 'round_sheet.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.store, required this.game});
  final LocalStore store;
  final Game game;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final Game _g = widget.game;

  Future<void> _save() => widget.store.writeMap('current', _g.toJson());

  Future<void> _addRound() async {
    final r = await showRoundSheet(context, players: _g.players);
    if (r == null) return;
    setState(() => _g.rounds.add(r));
    await _save();
    if (_g.rounds.length % 4 == 0) AdsService.instance.showInterstitialAtBreak();
    if (_g.finished && mounted) _showWinner();
  }

  Future<void> _editRound(int i) async {
    final r = await showRoundSheet(context, players: _g.players, initial: _g.rounds[i]);
    if (r == null) return;
    setState(() => _g.rounds[i] = r);
    await _save();
  }

  Future<void> _undo() async {
    if (_g.rounds.isEmpty) return;
    final ok = await confirmDialog(context,
        title: 'حذف آخر جولة؟', confirmText: 'حذف', destructive: true);
    if (!ok) return;
    setState(() => _g.rounds.removeLast());
    await _save();
  }

  String _summary() {
    final t = totals(scoreRounds(_g.rounds), _g.players.length);
    final order = List.generate(_g.players.length, (i) => i)..sort((a, b) => t[b].compareTo(t[a]));
    final b = StringBuffer('نتيجة الإستيميشن بعد ${_g.rounds.length} جولة:\n');
    for (final i in order) {
      b.writeln('${_g.players[i]}: ${t[i]}');
    }
    return b.toString().trim();
  }

  void _showWinner() {
    final t = totals(scoreRounds(_g.rounds), _g.players.length);
    var best = 0;
    for (var i = 1; i < t.length; i++) {
      if (t[i] > t[best]) best = i;
    }
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('انتهت اللعبة'),
        content: Text('الفائز: ${_g.players[best]} بـ ${t[best]} نقطة'),
        actions: [
          TextButton(
            onPressed: () => SharePlus.instance.share(ShareParams(text: _summary())),
            child: const Text('مشاركة'),
          ),
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('تمام')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = scoreRounds(_g.rounds);
    final t = totals(results, _g.players.length);
    final scheme = Theme.of(context).colorScheme;
    final nextMultiplier = results.isEmpty
        ? 1
        : (results.last.allFailed ? (results.last.multiplier >= 2 ? 4 : 2) : 1);
    return AdScaffold(
      appBar: AppBar(
        title: Text('الجولة ${_g.rounds.length} من ${_g.maxRounds}'),
        actions: [
          IconButton(tooltip: 'تراجع', icon: const Icon(Icons.undo), onPressed: _g.rounds.isEmpty ? null : _undo),
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.share),
            onPressed: () => SharePlus.instance.share(ShareParams(text: _summary())),
          ),
        ],
      ),
      floatingActionButton: _g.finished
          ? null
          : FloatingActionButton.extended(
              onPressed: _addRound,
              icon: const Icon(Icons.add),
              label: Text(nextMultiplier > 1 ? 'جولة (×$nextMultiplier)' : 'جولة'),
            ),
      body: ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
        Row(children: [
          for (var i = 0; i < _g.players.length; i++)
            Expanded(
              child: Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  child: Column(children: [
                    Text(_g.players[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${t[i]}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
            ),
        ]),
        if (_g.rounds.isEmpty)
          const EmptyState(
            icon: Icons.style_outlined,
            title: 'ابدأ أول جولة',
            subtitle: 'أدخل طلب كل لاعب وأكلاته بعد نهاية الجولة.',
          ),
        for (var r = results.length - 1; r >= 0; r--)
          Card(
            child: InkWell(
              onTap: () => _editRound(r),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    'جولة ${r + 1}'
                    '${results[r].multiplier > 1 ? ' ×${results[r].multiplier}' : ''}'
                    '${results[r].cancelled ? ' (ملغاة)' : ''}'
                    '${kindOf(_g.rounds[r]) == RoundKind.over ? ' · أوفر' : ' · أندر'}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Row(children: [
                    for (var i = 0; i < _g.players.length; i++)
                      Expanded(
                        child: Column(children: [
                          Text(_label(_g.rounds[r][i]), style: Theme.of(context).textTheme.bodySmall),
                          Text(
                            '${results[r].scores[i] > 0 ? '+' : ''}${results[r].scores[i]}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: results[r].scores[i] < 0 ? scheme.error : null,
                            ),
                          ),
                        ]),
                      ),
                  ]),
                ]),
              ),
            ),
          ),
      ]),
    );
  }

  String _label(Bid b) {
    final tags = [
      if (b.call) 'كول',
      if (b.withCall) 'ويذ',
      if (b.risk) 'ريسك',
    ];
    final base = b.dash ? 'داش ${b.tricks}' : '${b.bid}/${b.tricks}';
    return tags.isEmpty ? base : '$base ${tags.join(' ')}';
  }
}
