import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../games.dart';
import '../store.dart';
import 'history_page.dart';
import 'match_page.dart';
import 'setup_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final MatchStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Match? _current;

  @override
  void initState() {
    super.initState();
    _current = widget.store.loadCurrent();
  }

  void _refresh() => setState(() => _current = widget.store.loadCurrent());

  Future<void> _openMatch(Match m) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MatchPage(store: widget.store, match: m)),
    );
    _refresh();
  }

  Future<void> _startNew(GamePreset preset) async {
    if (_current != null && !_current!.isFinished && _current!.rounds.isNotEmpty) {
      final ok = await confirmDialog(
        context,
        title: 'عندك صكة لم تنته',
        message: 'بدء صكة جديدة يحذف الصكة الحالية (${presetById(_current!.presetId).name}).',
        confirmText: 'ابدأ جديدة',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    final m = await Navigator.push<Match>(
      context,
      MaterialPageRoute(builder: (_) => SetupPage(preset: preset)),
    );
    if (m == null || !mounted) return;
    await widget.store.saveCurrent(m);
    await _openMatch(m);
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'السجل',
            icon: const Icon(Icons.history),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HistoryPage(store: widget.store)),
              );
            },
          ),
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutSettingsPage(config: appConfig)),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          if (current != null && !current.isFinished)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Card(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    leading: const Icon(Icons.play_circle_fill, size: 36),
                    title: Text('أكمل صكة ${presetById(current.presetId).name}'),
                    subtitle: Text(
                      '${current.names.join(' ضد ')} • ${current.totals.join(' - ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => _openMatch(current),
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text('اختر اللعبة',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                // ارتفاع ثابت يتكيف مع حجم الخط في إعدادات الهاتف.
                mainAxisExtent: 96 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6) + 24,
              ),
              delegate: SliverChildListDelegate([
                for (final p in presets) _GameTile(preset: p, onTap: () => _startNew(p)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.preset, required this.onTap});
  final GamePreset preset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(preset.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(preset.region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              Text(ruleLabel(preset.rule, preset.limit),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.primary)),
            ],
          ),
        ),
      ),
    );
  }
}
