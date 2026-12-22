import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../config.dart';
import '../rakat.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final today = widget.store.getInt('count_${Fmt.date(DateTime.now())}');
    return AdScaffold(
      appBar: AppBar(title: Text(appConfig.appName), actions: [SettingsButton(config: appConfig)]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Text('اختر الصلاة', style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('ثم ضع الهاتف أمامك والمس الشاشة عند كل سجدة.', style: t.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              for (final p in prayers)
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => CounterPage(prayer: p, store: widget.store)));
                      if (mounted) setState(() {});
                    },
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(p.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                          Text('${p.rakat} ${p.rakat == 1 ? 'ركعة' : (p.rakat == 2 ? 'ركعتان' : 'ركعات')}', style: t.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ),
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _custom,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_rounded, color: Brand.green),
                        Text('عدد آخر', style: t.titleMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (today > 0) ...[
            const SizedBox(height: 16),
            Text('صلواتك المعدودة اليوم: $today', textAlign: TextAlign.center, style: t.bodyMedium),
          ],
        ],
      ),
    );
  }

  Future<void> _custom() async {
    final c = TextEditingController();
    final n = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('كم ركعة؟'),
        content: TextField(controller: c, autofocus: true, keyboardType: TextInputType.number),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, Fmt.parse(c.text)?.round()), child: const Text('ابدأ')),
        ],
      ),
    );
    if (n == null || n <= 0 || n > 20 || !mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => CounterPage(prayer: Prayer('custom', 'صلاة', n), store: widget.store)));
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key, required this.prayer, required this.store});
  final Prayer prayer;
  final LocalStore store;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  late final PrayerCount _c = PrayerCount(widget.prayer.rakat);
  bool _counted = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void dispose() {
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  void _tap() {
    if (_c.done) return;
    final rakah = _c.add();
    if (_c.done) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 250), HapticFeedback.heavyImpact);
      if (!_counted) {
        _counted = true;
        final k = 'count_${Fmt.date(DateTime.now())}';
        widget.store.setInt(k, widget.store.getInt(k) + 1);
      }
    } else if (rakah) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final total = widget.prayer.rakat;
    final shown = _c.done ? total : _c.current;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.prayer.name),
        actions: [
          IconButton(tooltip: 'تراجع عن سجدة', icon: const Icon(Icons.undo_rounded), onPressed: _c.sujood == 0 ? null : () => setState(_c.undo)),
          IconButton(tooltip: 'من جديد', icon: const Icon(Icons.restart_alt_rounded), onPressed: () => setState(() => _c.sujood = 0)),
        ],
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Semantics(
          button: true,
          label: 'سجدة',
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_c.done ? 'انتهت' : 'الركعة', style: t.headlineSmall),
                Text(
                  '$shown',
                  style: t.displayLarge?.copyWith(fontSize: 160, fontWeight: FontWeight.w900, color: _c.done ? Brand.greenDeep : Brand.green, height: 1.1),
                ),
                Text('من $total', style: t.headlineSmall),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 2; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_c.done || i < _c.inRakah) ? Brand.green : Colors.transparent,
                            border: Border.all(color: Brand.green, width: 3),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text('السجدات في هذه الركعة', style: t.bodySmall),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(_c.hint, textAlign: TextAlign.center, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (_c.done) ...[
                  const SizedBox(height: 24),
                  FilledButton(onPressed: () => Navigator.pop(context), child: const Text('تم')),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
