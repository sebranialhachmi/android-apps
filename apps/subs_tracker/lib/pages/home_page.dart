import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../models.dart';
import '../store.dart';
import 'sub_sheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final SubsStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<Subscription> _subs = widget.store.load();
  int _changes = 0;

  @override
  void initState() {
    super.initState();
    // نعيد جدولة التذكيرات عند كل فتح، لأن كل تذكير يغطي التجديد القادم فقط.
    WidgetsBinding.instance.addPostFrameCallback((_) => _rescheduleAll());
  }

  String get _cur => widget.store.currency;

  Future<void> _rescheduleAll() async {
    try {
      for (final s in _subs) {
        await _schedule(s);
      }
    } catch (_) {
      // التذكيرات غير متاحة (مثلًا في الاختبارات).
    }
  }

  Future<void> _schedule(Subscription s) async {
    final id = Reminders.idFor(s.id);
    await Reminders.instance.cancel(id);
    if (s.paused || s.remindDaysBefore < 0) return;
    final now = DateTime.now();
    var renewal = s.nextRenewal(now);
    var at = DateTime(renewal.year, renewal.month, renewal.day - s.remindDaysBefore, 10);
    if (!at.isAfter(now)) {
      renewal = s.nextRenewal(renewal.add(const Duration(days: 1)));
      at = DateTime(renewal.year, renewal.month, renewal.day - s.remindDaysBefore, 10);
    }
    final when = s.remindDaysBefore == 0 ? 'اليوم' : 'بعد ${s.remindDaysBefore} ${s.remindDaysBefore == 1 ? 'يوم' : 'أيام'}';
    await Reminders.instance.schedule(
      id: id,
      title: 'تجديد ${s.name} $when',
      body: 'سيُخصم ${Fmt.money(s.amount, _cur)} يوم ${Fmt.date(renewal)}. ألغِه قبلها إن لم تعد تحتاجه.',
      at: at,
    );
  }

  Future<void> _persist() async {
    setState(() {});
    await widget.store.save(_subs);
  }

  Future<void> _edit([Subscription? s]) async {
    final r = await showSubSheet(context, currency: _cur, existing: s);
    if (r == null) return;
    final i = _subs.indexWhere((x) => x.id == r.id);
    if (i >= 0) {
      _subs[i] = r;
    } else {
      _subs.add(r);
    }
    await _persist();
    if (r.remindDaysBefore >= 0) {
      try {
        await Reminders.instance.requestPermission();
        await _schedule(r);
      } catch (_) {}
    }
    _changes++;
    if (_changes % 3 == 0) AdsService.instance.showInterstitialAtBreak();
  }

  Future<void> _delete(Subscription s) async {
    _subs.removeWhere((x) => x.id == s.id);
    await _persist();
    try {
      await Reminders.instance.cancel(Reminders.idFor(s.id));
    } catch (_) {}
  }

  Future<void> _togglePause(Subscription s) async {
    s.paused = !s.paused;
    await _persist();
    try {
      await _schedule(s);
    } catch (_) {}
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AboutSettingsPage(
          config: appConfig,
          extra: [
            StatefulBuilder(
              builder: (context, setLocal) => ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: const Text('العملة'),
                subtitle: Text(currencies[_cur] ?? _cur),
                onTap: () async {
                  final c = await showDialog<String>(
                    context: context,
                    builder: (ctx) => SimpleDialog(
                      title: const Text('اختر العملة'),
                      children: [
                        for (final e in currencies.entries)
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(ctx, e.key),
                            child: Text('${e.value} (${e.key})'),
                          ),
                      ],
                    ),
                  );
                  if (c != null) {
                    await widget.store.setCurrency(c);
                    setLocal(() {});
                  }
                },
              ),
            ),
          ],
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sorted = [..._subs]..sort((a, b) {
        if (a.paused != b.paused) return a.paused ? 1 : -1;
        return a.daysLeft(now).compareTo(b.daysLeft(now));
      });
    final totals = Totals.of(_subs);
    final scheme = Theme.of(context).colorScheme;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('اشتراك'),
      ),
      body: _subs.isEmpty
          ? const EmptyState(
              icon: Icons.subscriptions_outlined,
              title: 'لا توجد اشتراكات',
              subtitle: 'أضف Netflix أو شاهد أو باقة الجوال لتعرف كم تدفع ومتى يتجدد',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              children: [
                Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Expanded(child: _Total(label: 'في الشهر', value: Fmt.money(totals.monthly, _cur))),
                      Expanded(child: _Total(label: 'في السنة', value: Fmt.money(totals.yearly, _cur))),
                      Expanded(child: _Total(label: 'نشط', value: '${totals.activeCount}')),
                    ]),
                  ),
                ),
                const SizedBox(height: 4),
                for (final s in sorted)
                  Dismissible(
                    key: ValueKey(s.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: AlignmentDirectional.centerEnd,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      color: scheme.errorContainer,
                      child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
                    ),
                    confirmDismiss: (_) =>
                        confirmDialog(context, title: 'حذف ${s.name}؟', destructive: true),
                    onDismissed: (_) => _delete(s),
                    child: Card(
                      child: ListTile(
                        onTap: () => _edit(s),
                        onLongPress: () => _togglePause(s),
                        leading: CircleAvatar(child: Text(s.name.characters.first)),
                        title: Text(s.name,
                            style: TextStyle(decoration: s.paused ? TextDecoration.lineThrough : null)),
                        subtitle: Text(s.paused
                            ? 'متوقف مؤقتًا (اضغط مطولًا للتفعيل)'
                            : '${Fmt.money(s.amount, _cur)} ${cycleLabels[s.cycle]} · ${Fmt.date(s.nextRenewal(now))}'),
                        trailing: s.paused ? null : _DaysBadge(days: s.daysLeft(now)),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(children: [
        FittedBox(
          child: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        Text(label),
      ]);
}

class _DaysBadge extends StatelessWidget {
  const _DaysBadge({required this.days});
  final int days;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soon = days <= 3;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: soon ? scheme.errorContainer : scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        days == 0 ? 'اليوم' : (days == 1 ? 'غدًا' : 'بعد $days يوم'),
        style: TextStyle(color: soon ? scheme.onErrorContainer : scheme.onSecondaryContainer),
      ),
    );
  }
}
