import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../goals.dart';
import 'goal_page.dart';
import 'goal_sheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<Goal> _goals = widget.store.readList('goals').map(Goal.fromJson).toList();

  Future<void> _save() => widget.store.writeList('goals', _goals.map((e) => e.toJson()).toList());

  Future<void> _add() async {
    final g = await showGoalSheet(context);
    if (g == null) return;
    setState(() => _goals.add(g));
    await _save();
  }

  Future<void> _open(Goal g) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalPage(
          goal: g,
          onChanged: () async {
            await _save();
            if (mounted) setState(() {});
          },
          onDelete: () async {
            setState(() => _goals.remove(g));
            await _save();
          },
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final saved = _goals.fold<double>(0, (s, g) => s + g.saved);
    final target = _goals.fold<double>(0, (s, g) => s + g.target);
    final done = _goals.where((g) => g.done).length;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [SettingsButton(config: appConfig)],
      ),
      floatingActionButton: _goals.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.add_rounded),
              label: const Text('هدف جديد'),
            ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          HeroCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مجموع مدخراتك', style: t.titleSmall?.copyWith(color: Colors.white70)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Fmt.money(saved),
                          style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _goals.isEmpty ? 'ابدأ بأول هدف' : '${_goals.length} أهداف · تحقق $done',
                        style: t.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                _Ring(value: target <= 0 ? 0 : (saved / target).clamp(0, 1).toDouble(), size: 76, light: true),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_goals.isEmpty) ...[
            const EmptyState(
              icon: Icons.savings_rounded,
              title: 'حصّالتك فاضية',
              subtitle: 'أضف هدفًا تدّخر له، مثل سيارة أو سفرة أو جوال جديد.',
            ),
            const SizedBox(height: 12),
            Center(
              child: FilledButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add_rounded),
                label: const Text('هدف جديد'),
              ),
            ),
          ] else ...[
            const SectionTitle('أهدافي'),
            const SizedBox(height: 8),
            for (final g in _goals) _GoalCard(goal: g, onTap: () => _open(g)),
          ],
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onTap});
  final Goal goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final monthly = goal.monthlyNeeded(DateTime.now());
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              IconBadge(goal.iconData, size: 48, color: goal.done ? Brand.gold : Brand.green),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: t.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${Fmt.money(goal.saved)} من ${Fmt.money(goal.target)}',
                      style: t.bodyMedium?.copyWith(color: Brand.inkSoft),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 8,
                        color: goal.done ? Brand.gold : Brand.green,
                      ),
                    ),
                    if (goal.done || monthly != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        goal.done ? 'تحقق الهدف' : '${Fmt.money(monthly!.ceilToDouble())} شهريًا للوصول في الموعد',
                        style: t.bodySmall?.copyWith(
                          color: goal.done ? Brand.gold : Brand.greenDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text('${(goal.progress * 100).floor()}%', style: t.titleMedium?.copyWith(color: Brand.greenDark)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.value, required this.size, this.light = false});
  final double value;
  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => CircularProgressIndicator(
                value: v,
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
                color: light ? Colors.white : Brand.green,
                backgroundColor: light ? Colors.white24 : Brand.mint,
              ),
            ),
          ),
          Text(
            '${(value * 100).floor()}%',
            style: TextStyle(
              color: light ? Colors.white : Brand.greenDark,
              fontWeight: FontWeight.w800,
              fontSize: size * .22,
            ),
          ),
        ],
      ),
    );
  }
}

/// حلقة التقدم، مستعملة أيضًا في صفحة الهدف.
Widget progressRing(double value, double size) => _Ring(value: value, size: size);
