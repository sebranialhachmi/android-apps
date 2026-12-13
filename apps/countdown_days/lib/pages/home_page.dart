import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../events.dart';
import '../store.dart';
import 'event_sheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final EventStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late List<CountdownEvent> _events;
  int _changes = 0;

  @override
  void initState() {
    super.initState();
    _events = widget.store.load();
    WidgetsBinding.instance.addObserver(this);
    widget.store.syncWidget(_events);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      widget.store.syncWidget(_events);
    }
  }

  List<CountdownEvent> get _sorted {
    final now = DateTime.now();
    final list = [..._events];
    list.sort((a, b) {
      final da = a.daysLeft(now) ?? 99999;
      final db = b.daysLeft(now) ?? 99999;
      final ka = da < 0 ? 100000 - da : da; // ما مضى في الأسفل
      final kb = db < 0 ? 100000 - db : db;
      return ka.compareTo(kb);
    });
    return list;
  }

  Future<void> _save() async {
    setState(() {});
    await widget.store.save(_events);
    await widget.store.syncWidget(_events);
    // إعلان بيني عند استراحة طبيعية: بعد عدة تعديلات فقط.
    _changes++;
    if (_changes % 3 == 0) AdsService.instance.showInterstitialAtBreak();
  }

  Future<void> _edit([CountdownEvent? e]) async {
    final result = await showEventSheet(context, e);
    if (result == null) return;
    final i = _events.indexWhere((x) => x.id == result.id);
    if (i >= 0) {
      _events[i] = result;
    } else {
      _events.add(result);
    }
    await _save();
  }

  Future<void> _addPreset() async {
    final have = _events.map((e) => e.id).toSet();
    final options = builtInEvents().where((e) => !have.contains(e.id)).toList();
    if (options.isEmpty) {
      showSnack(context, 'أضفت كل المناسبات الجاهزة');
      return;
    }
    final picked = await showModalBottomSheet<CountdownEvent>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('مناسبات جاهزة', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final o in options)
              ListTile(
                leading: Icon(eventIcons[o.icon % eventIcons.length]),
                title: Text(o.title),
                subtitle: Text(_whenLabel(o)),
                onTap: () => Navigator.pop(c, o),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    _events.add(picked);
    await _save();
  }

  Future<void> _actions(CountdownEvent e) async {
    final pinned = widget.store.pinnedId == e.id;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.widgets_outlined),
            title: Text(pinned ? 'معروضة في الويدجت' : 'اعرضها في ويدجت الشاشة'),
            enabled: !pinned,
            onTap: () => Navigator.pop(c, 'pin'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('تعديل'),
            onTap: () => Navigator.pop(c, 'edit'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('حذف'),
            onTap: () => Navigator.pop(c, 'delete'),
          ),
        ]),
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'pin':
        await widget.store.setPinned(e.id);
        await _save();
        if (mounted) {
          showSnack(context, 'أضف ويدجت "كم باقي" من شاشة الهاتف الرئيسية لتظهر عليها');
        }
      case 'edit':
        await _edit(e);
      case 'delete':
        if (await confirmDialog(context, title: 'حذف "${e.title}"؟', destructive: true)) {
          _events.removeWhere((x) => x.id == e.id);
          await _save();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _sorted;
    final now = DateTime.now();
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'مناسبات جاهزة',
            icon: const Icon(Icons.auto_awesome),
            onPressed: _addPreset,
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('مناسبة'),
      ),
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.hourglass_empty,
              title: 'لا توجد مناسبات',
              subtitle: 'أضف مناسبة أو اختر من المناسبات الجاهزة',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              itemCount: list.length,
              itemBuilder: (c, i) {
                final e = list[i];
                final big = i == 0;
                return _EventCard(
                  event: e,
                  days: e.daysLeft(now),
                  big: big,
                  pinned: widget.store.pinnedId == e.id,
                  onTap: () => _actions(e),
                );
              },
            ),
    );
  }
}

String _whenLabel(CountdownEvent e) {
  final n = e.next(DateTime.now());
  final base = n == null ? '' : Fmt.date(n);
  switch (e.repeat) {
    case Repeat.hijriYearly:
      return '$base · ${e.hDay} ${hijriMonths[e.hMonth - 1]} كل سنة';
    case Repeat.yearly:
      return '$base · كل سنة';
    case Repeat.monthly:
      return '$base · يوم ${e.dayOfMonth} من كل شهر';
    case Repeat.once:
      return base;
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.days,
    required this.big,
    required this.pinned,
    required this.onTap,
  });

  final CountdownEvent event;
  final int? days;
  final bool big;
  final bool pinned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final d = days;
    final String count;
    final String unit;
    if (d == null) {
      count = '—';
      unit = '';
    } else if (d == 0) {
      count = 'اليوم';
      unit = '';
    } else if (d < 0) {
      count = '${-d}';
      unit = 'يوم مضى';
    } else {
      count = '$d';
      unit = d == 1 ? 'يوم' : (d <= 10 ? 'أيام' : 'يومًا');
    }
    return Card(
      color: big ? scheme.primaryContainer : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(big ? 20 : 14),
          child: Row(children: [
            Icon(eventIcons[event.icon % eventIcons.length], size: big ? 40 : 28, color: scheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: big ? 20 : 16, fontWeight: FontWeight.bold)),
                  ),
                  if (pinned) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.widgets, size: 16, color: scheme.secondary),
                  ],
                ]),
                const SizedBox(height: 4),
                Text(_whenLabel(event),
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: scheme.onSurfaceVariant)),
              ]),
            ),
            const SizedBox(width: 8),
            Column(children: [
              Text(count,
                  style: TextStyle(
                      fontSize: big ? 40 : 26, fontWeight: FontWeight.w800, color: scheme.primary)),
              if (unit.isNotEmpty) Text(unit, style: TextStyle(color: scheme.onSurfaceVariant)),
            ]),
          ]),
        ),
      ),
    );
  }
}
