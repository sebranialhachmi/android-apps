import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../wheel.dart';
import 'draw_page.dart';
import 'edit_list_page.dart';
import 'wheel_painter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final _rnd = math.Random();
  late final List<WheelList> _lists = _load();
  late String _currentId = widget.store.getString('current') ?? _lists.first.id;
  late final AnimationController _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  Animation<double>? _anim;
  double _rotation = 0;
  bool _removeWinner = false;
  final List<String> _removed = [];
  String? _winner;
  int _lastTick = -1;

  List<WheelList> _load() {
    final raw = widget.store.readList('lists');
    final lists = raw.map(WheelList.fromJson).where((l) => l.id.isNotEmpty).toList();
    return lists.isEmpty ? defaultLists() : lists;
  }

  WheelList get _current => _lists.firstWhere((l) => l.id == _currentId, orElse: () => _lists.first);
  List<String> get _items => _current.items.where((e) => !_removed.contains(e)).toList();

  Future<void> _save() => widget.store.writeList('lists', _lists.map((e) => e.toJson()).toList());

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      final a = _anim;
      if (a == null) return;
      setState(() => _rotation = a.value);
      final n = _items.length;
      if (n > 1) {
        final i = indexAt(_rotation, n);
        if (i != _lastTick) {
          _lastTick = i;
          HapticFeedback.selectionClick();
        }
      }
    });
    _ctrl.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _spin() {
    final items = _items;
    if (items.length < 2 || _ctrl.isAnimating) return;
    final index = _rnd.nextInt(items.length);
    final jitter = (_rnd.nextDouble() - .5) * (twoPi / items.length) * .6;
    final end = targetRotation(index: index, count: items.length, from: _rotation, turns: 5 + _rnd.nextInt(3)) + jitter;
    _anim = Tween(begin: _rotation, end: end).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutQuart));
    setState(() => _winner = null);
    _ctrl.forward(from: 0);
  }

  void _finish() {
    final items = _items;
    final w = items[indexAt(_rotation, items.length)];
    HapticFeedback.heavyImpact();
    setState(() => _winner = w);
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        icon: const Icon(Icons.emoji_events_rounded, size: 44, color: Brand.gold),
        title: Text(w, textAlign: TextAlign.center, style: Theme.of(c).textTheme.headlineSmall),
        content: Text(_current.name, textAlign: TextAlign.center),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(c);
              if (_removeWinner) {
                setState(() {
                  _removed.add(w);
                  _rotation = _rotation % twoPi;
                });
              }
            },
            child: Text(_removeWinner ? 'إخراجه والتالي' : 'تمام'),
          ),
        ],
        actionsAlignment: MainAxisAlignment.center,
      ),
    );
  }

  Future<void> _edit(WheelList? l) async {
    final res = await Navigator.push<WheelList?>(
      context,
      MaterialPageRoute(builder: (_) => EditListPage(initial: l)),
    );
    if (res == null) return;
    setState(() {
      final i = _lists.indexWhere((e) => e.id == res.id);
      if (res.items.isEmpty) {
        if (i >= 0 && _lists.length > 1) _lists.removeAt(i);
      } else if (i >= 0) {
        _lists[i] = res;
      } else {
        _lists.add(res);
      }
      if (_lists.any((e) => e.id == res.id)) _currentId = res.id;
      _currentId = _lists.any((e) => e.id == _currentId) ? _currentId : _lists.first.id;
      _removed.clear();
      _winner = null;
    });
    await widget.store.setString('current', _currentId);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final t = Theme.of(context).textTheme;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [SettingsButton(config: appConfig)],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final l in _lists)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(l.name),
                  selected: l.id == _currentId,
                  onSelected: (_) {
                    widget.store.setString('current', l.id);
                    setState(() {
                      _currentId = l.id;
                      _removed.clear();
                      _winner = null;
                    });
                  },
                ),
              ),
            ActionChip(
              avatar: const Icon(Icons.add_rounded, size: 18),
              label: const Text('قائمة جديدة'),
              onPressed: () => _edit(null),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(builder: (context, box) {
            final size = box.maxWidth * .92;
            return Stack(alignment: Alignment.center, children: [
              Container(
                width: size + 16,
                height: size + 16,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: Brand.softShadow(2)),
              ),
              if (items.length >= 2)
                SizedBox.square(
                  dimension: size,
                  child: CustomPaint(painter: WheelPainter(items, _rotation)),
                )
              else
                SizedBox.square(
                  dimension: size,
                  child: const EmptyState(icon: Icons.edit_note_rounded, title: 'أضف خيارين على الأقل'),
                ),
              GestureDetector(
                onTap: _spin,
                child: Container(
                  width: size * .26,
                  height: size * .26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: Brand.deepGradient,
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: Brand.softShadow(1.4),
                  ),
                  alignment: Alignment.center,
                  child: const Text('لفّ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
                ),
              ),
              Positioned(
                top: 0,
                child: const SizedBox(width: 30, height: 34, child: CustomPaint(painter: PointerPainter())),
              ),
            ]);
          }),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _winner == null
              ? Text(
                  _ctrl.isAnimating ? 'العجلة تدور…' : 'اضغط لفّ في وسط العجلة',
                  key: const ValueKey('hint'),
                  textAlign: TextAlign.center,
                  style: t.titleMedium?.copyWith(color: Brand.inkSoft),
                )
              : HeroCard(
                  key: ValueKey(_winner),
                  child: Row(children: [
                    const Icon(Icons.emoji_events_rounded, size: 34),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('النتيجة: $_winner',
                          style: t.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: SwitchListTile(
            value: _removeWinner,
            onChanged: (v) => setState(() => _removeWinner = v),
            title: const Text('إخراج الفائز بعد كل لفّة'),
            subtitle: Text(_removed.isEmpty ? 'مفيد للقرعة والترتيب' : 'خرج: ${_removed.join('، ')}'),
          ),
        ),
        if (_removed.isNotEmpty)
          TextButton.icon(
            onPressed: () => setState(_removed.clear),
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('إرجاع كل الأسماء'),
          ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.edit_rounded),
              label: const Text('تعديل القائمة'),
              onPressed: () => _edit(_current),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              icon: const Icon(Icons.format_list_numbered_rounded),
              label: const Text('قرعة بعدة فائزين'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DrawPage(list: _current)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }
}
