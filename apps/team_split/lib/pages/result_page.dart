import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../teams.dart';

const _teamColors = [Brand.green, Color(0xFF9AA8A0), Brand.gold, Color(0xFF2F7BD8), Color(0xFFD9534F), Color(0xFF2B2B2B), Color(0xFFF08A24), Color(0xFF7E57C2)];

class ResultPage extends StatefulWidget {
  const ResultPage({super.key, required this.initial, required this.regenerate, required this.balanced});
  final List<List<Player>> initial;
  final List<List<Player>> Function() regenerate;
  final bool balanced;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  late List<List<Player>> _teams = widget.initial;
  int _round = 0;

  String get _text {
    final b = StringBuffer('تقسيم الفرق\n');
    for (var i = 0; i < _teams.length; i++) {
      b.writeln('\n${teamNames[i % teamNames.length]} (${_teams[i].length}):');
      for (final p in _teams[i]) {
        b.writeln('• ${p.name}');
      }
    }
    return b.toString().trim();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AdScaffold(
      appBar: AppBar(
        title: const Text('التشكيلة'),
        actions: [
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.share_rounded),
            onPressed: () => SharePlus.instance.share(ShareParams(text: _text)),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() {
          _teams = widget.regenerate();
          _round++;
        }),
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('أعد التقسيم'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
        for (var i = 0; i < _teams.length; i++)
          FadeSlideIn(
            key: ValueKey('$_round-$i'),
            delay: Duration(milliseconds: 80 * i),
            child: Card(
              clipBehavior: Clip.antiAlias,
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  color: _teamColors[i % _teamColors.length],
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    const Icon(Icons.shield_rounded, color: Colors.white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(teamNames[i % teamNames.length],
                          style: t.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                    Text(
                      widget.balanced ? '${_teams[i].length} لاعبين · قوة ${teamLevel(_teams[i])}' : '${_teams[i].length} لاعبين',
                      style: t.bodySmall?.copyWith(color: Colors.white),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final p in _teams[i])
                      Chip(
                        avatar: CircleAvatar(
                          backgroundColor: Brand.mint,
                          child: Text(p.name.characters.first, style: const TextStyle(color: Brand.greenDark, fontSize: 12)),
                        ),
                        label: Text(p.name),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}
