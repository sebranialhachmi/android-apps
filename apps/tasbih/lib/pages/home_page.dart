import 'dart:convert';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../tasbih.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  LocalStore get s => widget.store;

  late List<String> _adhkar = [
    ...defaultAdhkar,
    ...s.readList('custom').map((e) => e['t'] as String),
  ];
  late int _dhikr = s.getInt('dhikr').clamp(0, _adhkar.length - 1);
  late int _target = s.getInt('target', fallback: 33);
  late int _count = s.getInt('count');
  late bool _haptic = s.getBool('haptic', fallback: true);
  late final DayStats _stats = DayStats.fromJson(
    (jsonDecode(s.getString('stats') ?? '{}') as Map).cast<String, dynamic>(),
  );
  bool _pulse = false;

  void _tap() {
    final (next, done) = press(_count, _target);
    _stats.add(DateTime.now());
    if (_haptic) {
      done ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
    }
    setState(() {
      _count = next;
      _pulse = !_pulse;
    });
    s.setInt('count', _count);
    s.setString('stats', jsonEncode(_stats.toJson()));
    if (done && mounted) {
      showSnack(context, 'أكملت $_target ✓ تقبّل الله');
    }
  }

  void _reset() {
    setState(() => _count = 0);
    s.setInt('count', 0);
  }

  void _pickDhikr(int i) {
    setState(() {
      _dhikr = i;
      _count = 0;
    });
    s.setInt('dhikr', i);
    s.setInt('count', 0);
  }

  Future<void> _addDhikr() async {
    final c = TextEditingController();
    final t = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ذكر جديد'),
        content: TextField(controller: c, autofocus: true, maxLines: 3, minLines: 1, decoration: const InputDecoration(hintText: 'اكتب الذكر')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('إضافة')),
        ],
      ),
    );
    if (t == null || t.isEmpty) return;
    final custom = s.readList('custom')..add({'t': t});
    await s.writeList('custom', custom);
    setState(() => _adhkar = [..._adhkar, t]);
    _pickDhikr(_adhkar.length - 1);
  }

  Future<void> _removeDhikr(int i) async {
    if (i < defaultAdhkar.length) return;
    if (!await confirmDialog(context, title: 'حذف هذا الذكر؟', destructive: true, confirmText: 'حذف')) return;
    final custom = s.readList('custom')..removeAt(i - defaultAdhkar.length);
    await s.writeList('custom', custom);
    setState(() => _adhkar = [..._adhkar]..removeAt(i));
    _pickDhikr(0);
  }

  Future<void> _pickTarget() async {
    final c = TextEditingController();
    final v = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(ctx).bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('الهدف', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in targets)
              ChoiceChip(
                label: Text(t == 0 ? 'بلا هدف' : '$t'),
                selected: _target == t,
                onSelected: (_) => Navigator.pop(ctx, t),
              ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: c,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'عدد آخر'),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(onPressed: () => Navigator.pop(ctx, Fmt.parse(c.text)?.round()), child: const Text('تم')),
          ]),
        ]),
      ),
    );
    if (v == null || v < 0) return;
    setState(() => _target = v);
    s.setInt('target', v);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final progress = _target > 0 ? (_count % _target) / _target : 0.0;
    final rounds = _target > 0 ? _count ~/ _target : 0;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: _haptic ? 'إيقاف الاهتزاز' : 'تشغيل الاهتزاز',
            icon: Icon(_haptic ? Icons.vibration_rounded : Icons.mobile_off_rounded),
            onPressed: () {
              setState(() => _haptic = !_haptic);
              s.setBool('haptic', _haptic);
            },
          ),
          SettingsButton(config: appConfig),
        ],
      ),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              for (var i = 0; i < _adhkar.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: GestureDetector(
                    onLongPress: () => _removeDhikr(i),
                    child: ChoiceChip(
                      label: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: Text(_adhkar[i], overflow: TextOverflow.ellipsis),
                      ),
                      selected: _dhikr == i,
                      onSelected: (_) => _pickDhikr(i),
                    ),
                  ),
                ),
              ActionChip(avatar: const Icon(Icons.add_rounded, size: 18), label: const Text('ذكر'), onPressed: _addDhikr),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
            _adhkar[_dhikr],
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: scheme.primary),
          ),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _tap,
            child: Center(
              child: LayoutBuilder(builder: (context, c) {
                final size = math.min(c.maxWidth, c.maxHeight) * 0.82;
                return AnimatedScale(
                  scale: _pulse ? 0.97 : 1,
                  duration: const Duration(milliseconds: 90),
                  child: SizedBox.square(
                    dimension: size,
                    child: Stack(alignment: Alignment.center, children: [
                      SizedBox.expand(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: progress),
                          duration: const Duration(milliseconds: 200),
                          builder: (_, v, _) => CircularProgressIndicator(
                            value: _target > 0 ? v : 0,
                            strokeWidth: 12,
                            strokeCap: StrokeCap.round,
                            backgroundColor: scheme.primaryContainer,
                          ),
                        ),
                      ),
                      Container(
                        width: size * 0.78,
                        height: size * 0.78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, 0.25)!],
                          ),
                          boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 10))],
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          FittedBox(
                            child: Text('$_count', style: t.displayLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          ),
                          Text(
                            _target > 0 ? 'من $_target${rounds > 0 ? ' · الدورة ${rounds + 1}' : ''}' : 'اضغط للعدّ',
                            style: t.bodyMedium?.copyWith(color: Colors.white70),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                );
              }),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickTarget,
                icon: const Icon(Icons.flag_rounded),
                label: Text(_target == 0 ? 'بلا هدف' : 'الهدف $_target'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _count == 0 ? null : _reset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('تصفير'),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(children: [
            Expanded(child: StatTile(icon: Icons.today_rounded, label: 'اليوم', value: Fmt.integer(_stats.on(now)))),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(
                icon: Icons.date_range_rounded,
                label: 'هذا الأسبوع',
                value: Fmt.integer(_stats.lastWeek(now).fold(0, (a, b) => a + b)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: StatTile(icon: Icons.local_fire_department_rounded, label: 'أيام متتالية', value: '${_stats.streak(now)}')),
          ]),
        ),
      ]),
    );
  }
}
