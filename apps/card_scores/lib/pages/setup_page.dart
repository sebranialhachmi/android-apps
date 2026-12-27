import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../games.dart';

/// إعداد الصكة: فرق أو لاعبين، الأسماء، والحد.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key, required this.preset});
  final GamePreset preset;

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  late PlayMode _mode = widget.preset.modes.first;
  late WinRule _rule = widget.preset.rule;
  late int _limit = widget.preset.limit;
  late int _players = widget.preset.defaultPlayers;
  final _controllers = List.generate(8, (_) => TextEditingController());
  final _limitCtrl = TextEditingController();

  bool get _isCustom => widget.preset.id == 'custom';

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    _limitCtrl.dispose();
    super.dispose();
  }

  int get _sides => _mode == PlayMode.teams ? 2 : _players;

  String _defaultName(int i) {
    if (_mode == PlayMode.teams) return i == 0 ? 'لنا' : 'لهم';
    return 'لاعب ${i + 1}';
  }

  bool get _usesRounds =>
      _rule == WinRule.highestAfterRounds || _rule == WinRule.lowestAfterRounds;

  void _start() {
    final names = [
      for (var i = 0; i < _sides; i++)
        _controllers[i].text.trim().isEmpty
            ? _defaultName(i)
            : _controllers[i].text.trim(),
    ];
    final custom = int.tryParse(_limitCtrl.text.trim());
    final limit = (custom != null && custom > 0) ? custom : _limit;
    Navigator.pop(
      context,
      Match(
        id: newId(),
        presetId: widget.preset.id,
        mode: _mode,
        rule: _rule,
        limit: limit,
        names: names,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.preset;
    final theme = Theme.of(context);
    final options = {...p.limitOptions, p.limit}.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: Text('صكة ${p.name}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (p.hint != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(p.hint!, style: theme.textTheme.bodyMedium),
            ),
          if (p.modes.length > 1) ...[
            GlideSegmentedButton<PlayMode>(
              segments: const [
                ButtonSegment(value: PlayMode.teams, label: Text('فريقان'), icon: Icon(Icons.groups)),
                ButtonSegment(value: PlayMode.players, label: Text('لاعبون'), icon: Icon(Icons.person)),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: 16),
          ],
          if (_isCustom) ...[
            Text('طريقة الفوز', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in WinRule.values)
                  ChoiceChip(
                    label: Text(switch (r) {
                      WinRule.highestToTarget => 'أول من يصل الحد',
                      WinRule.highestAfterRounds => 'الأعلى بعد جولات',
                      WinRule.lowestAfterRounds => 'الأقل بعد جولات',
                      WinRule.eliminationAt => 'الخروج عند الحد',
                    }),
                    selected: _rule == r,
                    onSelected: (_) => setState(() => _rule = r),
                  ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          if (_mode == PlayMode.players) ...[
            Row(
              children: [
                Text('عدد اللاعبين', style: theme.textTheme.titleSmall),
                const Spacer(),
                IconButton.filledTonal(
                  onPressed: _players > 2 ? () => setState(() => _players--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text('$_players', style: theme.textTheme.titleLarge),
                ),
                IconButton.filledTonal(
                  onPressed: _players < 8 ? () => setState(() => _players++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Text('الأسماء (اختياري)', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (var i = 0; i < _sides; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: _controllers[i],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: _defaultName(i),
                  prefixIcon: Icon(_mode == PlayMode.teams ? Icons.groups : Icons.person),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(_usesRounds ? 'عدد الجولات' : 'الحد (النقاط)',
              style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                ChoiceChip(
                  label: Text('$o'),
                  selected: _limit == o && _limitCtrl.text.isEmpty,
                  onSelected: (_) => setState(() {
                    _limit = o;
                    _limitCtrl.clear();
                  }),
                ),
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _limitCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'رقم آخر',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _start,
            icon: const Icon(Icons.play_arrow),
            label: const Text('ابدأ الصكة'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          ),
        ],
      ),
    );
  }
}
