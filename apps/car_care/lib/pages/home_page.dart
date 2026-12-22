import 'package:app_core/app_core.dart';
import 'package:cloud_sync/cloud_sync.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../models.dart';
import '../store.dart';
import 'car_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, this.scheduleOnOpen = true});
  final CarStore store;
  final bool scheduleOnOpen;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late List<Car> _cars = widget.store.load();

  @override
  void initState() {
    super.initState();
    if (widget.scheduleOnOpen) scheduleReminders(_cars);
    widget.store.revision.addListener(_reload);
  }

  void _reload() => setState(() => _cars = widget.store.load());

  @override
  void dispose() {
    widget.store.revision.removeListener(_reload);
    super.dispose();
  }

  Future<void> _persist([Set<String> removed = const {}]) async {
    await widget.store.save(_cars);
    if (widget.scheduleOnOpen) await scheduleReminders(_cars, removedIds: removed);
  }

  Future<void> _add() async {
    final name = TextEditingController();
    final km = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('سيارة جديدة'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم', hintText: 'كامري 2020')),
          TextField(
            controller: km,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'العداد الحالي (كم)'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('إضافة')),
        ],
      ),
    );
    if (ok != true) return;
    final car = Car(
      name: name.text.trim().isEmpty ? 'سيارتي' : name.text.trim(),
      km: (Fmt.parse(km.text) ?? 0).round(),
    );
    setState(() => _cars.add(car));
    await _persist();
    if (mounted) await _open(car);
  }

  Future<void> _open(Car car) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CarPage(
          car: car,
          onChanged: _persist,
          onDelete: () async {
            setState(() => _cars.remove(car));
            await _persist({for (final i in car.items) i.id});
          },
        ),
      ),
    );
    setState(() {});
    AdsService.instance.showInterstitialAtBreak();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          if (CloudSync.instance.enabled)
            ListenableBuilder(
              listenable: CloudSync.instance,
              builder: (context, _) => IconButton(
                tooltip: CloudSync.instance.signedIn ? 'حسابي' : 'أنشئ حسابًا',
                icon: Icon(CloudSync.instance.signedIn ? Icons.cloud_done_rounded : Icons.account_circle_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CloudAccountPage(hasLocalData: () => widget.store.load().isNotEmpty)),
                ),
              ),
            ),
          SettingsButton(config: appConfig),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('سيارة'),
      ),
      body: _cars.isEmpty
          ? const EmptyState(
              icon: Icons.directions_car_outlined,
              title: 'أضف سيارتك',
              subtitle: 'تابع الزيت والإطارات والفحص التقني ورخصة السير والتأمين، وخذ تذكيرًا قبل الموعد.',
            )
          : ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
              for (final c in _cars) _tile(c, now),
            ]),
    );
  }

  Widget _tile(Car c, DateTime now) {
    final overdue = c.items.where((i) => i.status(now, c.km) == Status.overdue).length;
    final soon = c.items.where((i) => i.status(now, c.km) == Status.soon).length;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.directions_car)),
        title: Text(c.name),
        subtitle: Text('${Fmt.integer(c.km)} كم'
            '${overdue > 0 ? ' · متأخر $overdue' : ''}'
            '${soon > 0 ? ' · قريب $soon' : ''}'),
        trailing: Icon(
          overdue > 0 ? Icons.error : (soon > 0 ? Icons.schedule : Icons.check_circle),
          color: overdue > 0 ? scheme.error : (soon > 0 ? Colors.orange : Colors.green),
        ),
        onTap: () => _open(c),
      ),
    );
  }
}
