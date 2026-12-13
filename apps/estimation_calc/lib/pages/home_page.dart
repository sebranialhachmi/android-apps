import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../scoring.dart';
import 'game_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final _names = List.generate(4, (i) {
    final saved = widget.store.getString('name$i');
    return TextEditingController(text: saved ?? 'لاعب ${i + 1}');
  });
  late int _rounds = widget.store.getInt('rounds', fallback: defaultRounds);

  Game? get _current {
    final m = widget.store.readMap('current');
    return m == null ? null : Game.fromJson(m);
  }

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _open(Game g) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => GamePage(store: widget.store, game: g)));
    setState(() {});
  }

  Future<void> _start() async {
    final names = [for (final c in _names) c.text.trim().isEmpty ? 'لاعب' : c.text.trim()];
    for (var i = 0; i < 4; i++) {
      await widget.store.setString('name$i', names[i]);
    }
    await widget.store.setInt('rounds', _rounds);
    final g = Game(players: names, maxRounds: _rounds);
    await widget.store.writeMap('current', g.toJson());
    await _open(g);
  }

  @override
  Widget build(BuildContext context) {
    final current = _current;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AboutSettingsPage(config: appConfig))),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (current != null && !current.finished)
          Card(
            child: ListTile(
              leading: const Icon(Icons.play_circle_fill),
              title: const Text('أكمل اللعبة الحالية'),
              subtitle: Text('${current.players.join('، ')}\nالجولة ${current.rounds.length + 1} من ${current.maxRounds}'),
              isThreeLine: true,
              onTap: () => _open(current),
            ),
          ),
        const SizedBox(height: 8),
        Text('لعبة جديدة', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (var i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextField(
              controller: _names[i],
              decoration: InputDecoration(labelText: 'اللاعب ${i + 1}', prefixIcon: const Icon(Icons.person_outline)),
            ),
          ),
        Row(children: [
          const Expanded(child: Text('عدد الجولات')),
          DropdownButton<int>(
            value: _rounds,
            items: [for (final n in [6, 10, 12, 18]) DropdownMenuItem(value: n, child: Text('$n'))],
            onChanged: (v) => setState(() => _rounds = v ?? defaultRounds),
          ),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _start, icon: const Icon(Icons.casino_outlined), label: const Text('ابدأ')),
        const SizedBox(height: 24),
        const _RulesCard(),
      ]),
    );
  }
}

class _RulesCard extends StatelessWidget {
  const _RulesCard();

  @override
  Widget build(BuildContext context) => const Card(
        child: ExpansionTile(
          title: Text('طريقة الحساب'),
          childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('• جبت طلبك: عدد الأكلات + 10.\n'
                '• كول أو ويذ: +10 إذا جبت، −10 إذا ما جبت.\n'
                '• الوحيد اللي جاب: +10. الوحيد اللي ما جاب: −10.\n'
                '• ريسك: +10 أو −10.\n'
                '• ما جبت: ناقص الفرق بين طلبك وأكلاتك.\n'
                '• داش كول: 25 في جولة أوفر و33 في جولة أندر، له أو عليه.\n'
                '• خسر الجميع: الجولة التالية ×2، وإذا تكرر تُلغى الجولة والتالية ×4.'),
          ],
        ),
      );
}
