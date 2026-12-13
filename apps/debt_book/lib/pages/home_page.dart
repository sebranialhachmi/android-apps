import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../models.dart';
import '../store.dart';
import 'person_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LedgerStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Ledger _ledger = widget.store.load();
  late String _currency = widget.store.currency;
  String _query = '';

  void _reload() => setState(() {
        _ledger = widget.store.load();
        _currency = widget.store.currency;
      });

  Future<void> _addPerson() async {
    final p = await showPersonDialog(context);
    if (p == null) return;
    _ledger.people.add(p);
    await widget.store.save(_ledger);
    if (!mounted) return;
    setState(() {});
    await _openPerson(p);
  }

  Future<void> _openPerson(Person p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PersonPage(store: widget.store, personId: p.id)),
    );
    _reload();
    // الرجوع من صفحة الشخص نقطة توقف طبيعية (مع حد زمني بين الإعلانات).
    AdsService.instance.showInterstitialAtBreak();
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AboutSettingsPage(
          config: appConfig,
          extra: [
            StatefulBuilder(
              builder: (context, setLocal) => ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: const Text('العملة'),
                subtitle: Text(currencies[widget.store.currency] ?? widget.store.currency),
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
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final people = _ledger.people
        .where((p) => _query.isEmpty || p.name.contains(_query) || p.phone.contains(_query))
        .toList()
      ..sort((a, b) => _ledger.lastActivity(b).compareTo(_ledger.lastActivity(a)));
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPerson,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('إضافة شخص'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _TotalCard(
                    label: 'لك عند الناس',
                    value: Fmt.money(_ledger.totalToReceive, _currency),
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TotalCard(
                    label: 'عليك للناس',
                    value: Fmt.money(_ledger.totalToPay, _currency),
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
          if (_ledger.people.length > 5)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'ابحث بالاسم أو الجوال',
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
            ),
          Expanded(
            child: _ledger.people.isEmpty
                ? const EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: 'دفترك فارغ',
                    subtitle: 'أضف أول زبون أو صديق، ثم سجّل ما أعطيته وما أخذته منه.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: people.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final p = people[i];
                      final b = _ledger.balanceOf(p.id);
                      final due = _ledger.nextDue(p.id);
                      return ListTile(
                        leading: CircleAvatar(child: Text(p.name.isEmpty ? '?' : p.name.characters.first)),
                        title: Text(p.name),
                        subtitle: due == null ? null : Text('موعد السداد ${Fmt.date(due)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(Fmt.money(b.abs(), _currency),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: b > 0
                                      ? Colors.green.shade700
                                      : b < 0
                                          ? theme.colorScheme.error
                                          : null,
                                  fontWeight: FontWeight.bold,
                                )),
                            Text(b > 0 ? 'لك' : b < 0 ? 'عليك' : 'خالص',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                        onTap: () => _openPerson(p),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(value,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: color, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

/// حوار إضافة أو تعديل شخص.
Future<Person?> showPersonDialog(BuildContext context, {Person? existing}) {
  final name = TextEditingController(text: existing?.name);
  final phone = TextEditingController(text: existing?.phone);
  return showDialog<Person>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(existing == null ? 'شخص جديد' : 'تعديل البيانات'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: name,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'الاسم'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'رقم الجوال (اختياري)',
              hintText: '05xxxxxxxx',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        FilledButton(
          onPressed: () {
            if (name.text.trim().isEmpty) return;
            if (existing != null) {
              existing
                ..name = name.text.trim()
                ..phone = phone.text.trim();
              Navigator.pop(ctx, existing);
            } else {
              Navigator.pop(
                  ctx, Person(id: newId(), name: name.text.trim(), phone: phone.text.trim()));
            }
          },
          child: const Text('حفظ'),
        ),
      ],
    ),
  );
}
