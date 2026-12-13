import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../games.dart';
import '../store.dart';
import 'match_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.store});
  final MatchStore store;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late List<Match> _items = widget.store.loadHistory();

  @override
  Widget build(BuildContext context) {
    return AdScaffold(
      appBar: AppBar(title: const Text('سجل الصكات')),
      body: _items.isEmpty
          ? const EmptyState(
              icon: Icons.history,
              title: 'لا توجد صكات منتهية بعد',
              subtitle: 'كل صكة تنتهي بفائز تُحفظ هنا تلقائيًا.',
            )
          : ListView.separated(
              itemCount: _items.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final m = _items[i];
                final w = m.winner;
                return Dismissible(
                  key: ValueKey(m.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: AlignmentDirectional.centerEnd,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) async {
                    await widget.store.deleteFromHistory(m.id);
                    setState(() => _items = widget.store.loadHistory());
                  },
                  child: ListTile(
                    leading: const Icon(Icons.emoji_events_outlined),
                    title: Text('${presetById(m.presetId).name}: ${w == null ? '-' : 'فاز ${m.names[w]}'}'),
                    subtitle: Text(
                        '${m.names.join(' ضد ')} • ${m.totals.join(' - ')} • ${Fmt.date(m.finishedAt ?? m.startedAt)}'),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MatchPage(store: widget.store, match: m, readOnly: true),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
