import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../domino.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late List<Game> _games = _load();

  List<Game> _load() {
    final out = <Game>[];
    for (final j in widget.store.readList('history')) {
      try {
        out.add(Game.fromJson(j));
      } catch (_) {}
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBarFrame(
        child: AppBar(title: const Text('الصكات السابقة'), actions: [
          if (_games.isNotEmpty)
            IconButton(
              tooltip: 'مسح السجل',
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () async {
                if (!await confirmDialog(context, title: 'مسح كل الصكات السابقة؟', destructive: true, confirmText: 'مسح')) return;
                await widget.store.writeList('history', []);
                setState(() => _games = []);
              },
            ),
        ]),
      ),
      body: _games.isEmpty
          ? ListView(padding: const EdgeInsets.all(16), children: const [
              EmptyState(icon: Icons.history_rounded, title: 'لا صكات سابقة بعد', subtitle: 'كل صكة تنتهي تُحفظ هنا.'),
            ])
          : ListView(padding: const EdgeInsets.all(16), children: [
              for (final g in _games)
                Dismissible(
                  key: ValueKey(g.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) async {
                    setState(() => _games.remove(g));
                    await widget.store.writeList('history', _games.map((e) => e.toJson()).toList());
                  },
                  background: Container(
                    alignment: AlignmentDirectional.centerEnd,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete_rounded),
                  ),
                  child: Card(
                    child: ListTile(
                      leading: Icon(Icons.emoji_events_rounded, color: g.winner == null ? Brand.inkSoft : Brand.gold),
                      title: Text(
                        [for (var i = 0; i < g.sides; i++) '${g.names[i]} ${g.totals[i]}'].join(' · '),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${Fmt.date(g.finishedAt ?? g.startedAt)} · ${g.rounds.length} جولة · إلى ${g.target}'
                          '${g.winner == null ? '' : ' · فاز ${g.names[g.winner!]}'}'),
                    ),
                  ),
                ),
            ]),
    );
  }
}
