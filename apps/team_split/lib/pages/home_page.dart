import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../teams.dart';
import 'result_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<Player> _players = widget.store.readList('players').map(Player.fromJson).toList();
  late int _teams = widget.store.getInt('teams', fallback: 2);
  late bool _balanced = widget.store.getBool('balanced', fallback: true);
  final _name = TextEditingController();
  final _focus = FocusNode();

  List<Player> get _present => _players.where((p) => p.present).toList();

  Future<void> _save() => widget.store.writeList('players', _players.map((e) => e.toJson()).toList());

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _add() {
    final names = _name.text.split(RegExp(r'[\n،,]')).map((e) => e.trim()).where((e) => e.isNotEmpty);
    if (names.isEmpty) return;
    setState(() {
      for (final n in names) {
        _players.add(Player(id: newId() + n, name: n));
      }
      _name.clear();
    });
    _focus.requestFocus();
    _save();
  }

  void _split() {
    final present = _present;
    if (present.length < 2) {
      showSnack(context, 'حدّد لاعبَين حاضرَين على الأقل');
      return;
    }
    final teams = splitTeams(present, _teams, balanced: _balanced, rnd: math.Random());
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          initial: teams,
          regenerate: () => splitTeams(present, _teams, balanced: _balanced, rnd: math.Random()),
          balanced: _balanced,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final present = _present.length;
    final perTeam = _teams == 0 ? 0 : (present / _teams).floor();
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [SettingsButton(config: appConfig)],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
        HeroCard(
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('$present لاعبًا حاضرًا', style: t.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(present < 2 ? 'أضف اللاعبين للبدء' : '$_teams فرق، حوالي $perTeam في كل فريق',
                    style: t.bodyMedium?.copyWith(color: Colors.white70)),
              ]),
            ),
            const Icon(Icons.sports_soccer_rounded, size: 46),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              Row(children: [
                const IconBadge(Icons.groups_rounded, size: 38),
                const SizedBox(width: 10),
                const Expanded(child: Text('عدد الفرق', style: TextStyle(fontWeight: FontWeight.w700))),
                IconButton.filledTonal(
                  onPressed: _teams > 2 ? () => _setTeams(_teams - 1) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('$_teams', style: t.titleLarge),
                ),
                IconButton.filledTonal(
                  onPressed: _teams < 8 ? () => _setTeams(_teams + 1) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ]),
              const SizedBox(height: 12),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('متوازن'), icon: Icon(Icons.balance_rounded)),
                  ButtonSegment(value: false, label: Text('عشوائي'), icon: Icon(Icons.shuffle_rounded)),
                ],
                selected: {_balanced},
                onSelectionChanged: (s) {
                  widget.store.setBool('balanced', s.first);
                  setState(() => _balanced = s.first);
                },
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: _split, icon: const Icon(Icons.shuffle_rounded), label: const Text('قسّم الفرق')),
        const SizedBox(height: 20),
        SectionTitle(
          'اللاعبون (${_players.length})',
          trailing: _players.isEmpty
              ? null
              : TextButton(
                  onPressed: () => setState(() {
                    final all = _players.every((p) => p.present);
                    for (final p in _players) {
                      p.present = !all;
                    }
                    _save();
                  }),
                  child: Text(_players.every((p) => p.present) ? 'إلغاء الكل' : 'تحديد الكل'),
                ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _name,
          focusNode: _focus,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'اسم اللاعب',
            hintText: 'يمكنك كتابة عدة أسماء بينها فاصلة',
            suffixIcon: IconButton(icon: const Icon(Icons.person_add_alt_1_rounded), onPressed: _add),
          ),
          onSubmitted: (_) => _add(),
        ),
        const SizedBox(height: 10),
        if (_players.isEmpty)
          const EmptyState(
            icon: Icons.group_add_rounded,
            title: 'لا يوجد لاعبون بعد',
            subtitle: 'أضف أسماء الشلة، وتبقى محفوظة للمباريات القادمة.',
          ),
        for (final p in _players)
          Card(
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 8),
              leading: Checkbox(
                value: p.present,
                onChanged: (v) {
                  setState(() => p.present = v ?? false);
                  _save();
                },
              ),
              title: Text(p.name, style: TextStyle(fontWeight: FontWeight.w700, color: p.present ? Brand.ink : Brand.inkSoft)),
              subtitle: _balanced ? _Stars(level: p.level, onChanged: (l) {
                setState(() => p.level = l);
                _save();
              }) : null,
              trailing: IconButton(
                tooltip: 'حذف',
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  setState(() => _players.remove(p));
                  _save();
                },
              ),
            ),
          ),
      ]),
    );
  }

  void _setTeams(int v) {
    widget.store.setInt('teams', v);
    setState(() => _teams = v);
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.level, required this.onChanged});
  final int level;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      const Flexible(child: Text('المستوى ', style: TextStyle(color: Brand.inkSoft), overflow: TextOverflow.ellipsis)),
      for (var i = 1; i <= 3; i++)
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onChanged(i),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Icon(i <= level ? Icons.star_rounded : Icons.star_border_rounded, color: Brand.gold, size: 20),
          ),
        ),
    ]);
  }
}
