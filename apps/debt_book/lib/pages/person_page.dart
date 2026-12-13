import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models.dart';
import '../store.dart';
import 'entry_sheet.dart';
import 'home_page.dart';

class PersonPage extends StatefulWidget {
  const PersonPage({super.key, required this.store, required this.personId});
  final LedgerStore store;
  final String personId;

  @override
  State<PersonPage> createState() => _PersonPageState();
}

class _PersonPageState extends State<PersonPage> {
  late Ledger _ledger = widget.store.load();
  late final String _currency = widget.store.currency;

  Person get _person => _ledger.people.firstWhere((p) => p.id == widget.personId);

  Future<void> _save() async {
    await widget.store.save(_ledger);
    setState(() => _ledger = widget.store.load());
  }

  Future<void> _scheduleReminder(Entry e) async {
    final id = Reminders.idFor(e.id);
    await Reminders.instance.cancel(id);
    final due = e.dueDate;
    if (due == null) return;
    final at = DateTime(due.year, due.month, due.day, 10);
    await Reminders.instance.schedule(
      id: id,
      title: 'موعد سداد: ${_person.name}',
      body: '${e.kind == EntryKind.gave ? 'لك عنده' : 'عليك له'} ${Fmt.money(e.amount, _currency)}',
      at: at,
    );
  }

  Future<void> _add(EntryKind kind) async {
    final e = await showEntrySheet(context, personId: widget.personId, kind: kind, currency: _currency);
    if (e == null) return;
    _ledger.entries.add(e);
    await _save();
    if (e.dueDate != null) {
      await Reminders.instance.requestPermission();
      await _scheduleReminder(e);
    }
  }

  Future<void> _edit(Entry e) async {
    final updated = await showEntrySheet(context,
        personId: widget.personId, kind: e.kind, currency: _currency, existing: e);
    if (updated == null) return;
    await _save();
    await _scheduleReminder(updated);
  }

  Future<void> _deleteEntry(Entry e) async {
    final ok = await confirmDialog(context,
        title: 'حذف هذه الحركة؟', confirmText: 'حذف', destructive: true);
    if (!ok) return;
    _ledger.entries.removeWhere((x) => x.id == e.id);
    await Reminders.instance.cancel(Reminders.idFor(e.id));
    await _save();
  }

  String _reminderText() {
    final b = _ledger.balanceOf(widget.personId);
    if (b > 0) {
      return 'السلام عليكم ${_person.name}،\nتذكير لطيف بأن المبلغ المتبقي هو ${Fmt.money(b, _currency)}.\nشاكرين لك.';
    }
    if (b < 0) {
      return 'السلام عليكم ${_person.name}،\nالمبلغ المتبقي لك عندي ${Fmt.money(-b, _currency)}.';
    }
    return 'السلام عليكم ${_person.name}، الحساب بيننا خالص. شكرًا لك.';
  }

  Future<void> _remind() async {
    final text = _reminderText();
    final number = whatsappNumber(_person.phone);
    if (number != null) {
      final uri = Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(text)}');
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    }
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _menu(String action) async {
    switch (action) {
      case 'edit':
        final p = await showPersonDialog(context, existing: _person);
        if (p != null) await _save();
      case 'delete':
        final ok = await confirmDialog(context,
            title: 'حذف ${_person.name}؟',
            message: 'ستُحذف كل حركاته أيضًا ولا يمكن التراجع.',
            confirmText: 'حذف',
            destructive: true);
        if (!ok) return;
        for (final e in _ledger.entriesOf(widget.personId)) {
          await Reminders.instance.cancel(Reminders.idFor(e.id));
        }
        _ledger.removePerson(widget.personId);
        await widget.store.save(_ledger);
        if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ledger.people.any((p) => p.id == widget.personId)) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final theme = Theme.of(context);
    final b = _ledger.balanceOf(widget.personId);
    final entries = _ledger.entriesOf(widget.personId);
    final green = Colors.green.shade700;
    return AdScaffold(
      appBar: AppBar(
        title: Text(_person.name),
        actions: [
          IconButton(
            tooltip: 'إرسال تذكير',
            onPressed: _remind,
            icon: const Icon(Icons.send_outlined),
          ),
          PopupMenuButton<String>(
            onSelected: _menu,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('تعديل الاسم والجوال')),
              PopupMenuItem(value: 'delete', child: Text('حذف الشخص')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: (b > 0 ? green : b < 0 ? theme.colorScheme.error : theme.colorScheme.outline)
                .withValues(alpha: 0.1),
            child: Column(
              children: [
                Text(b > 0 ? 'لك عنده' : b < 0 ? 'عليك له' : 'الحساب خالص',
                    style: theme.textTheme.titleMedium),
                Text(Fmt.money(b.abs(), _currency),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: b > 0 ? green : b < 0 ? theme.colorScheme.error : null,
                    )),
                if (b != 0)
                  TextButton.icon(
                    onPressed: _remind,
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(_person.phone.isEmpty ? 'مشاركة رسالة تذكير' : 'تذكير عبر واتساب'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'لا توجد حركات',
                    subtitle: 'سجّل "أعطيت" عند البيع بالدَّين، و"أخذت" عند السداد.',
                  )
                : ListView.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final e = entries[i];
                      final isGave = e.kind == EntryKind.gave;
                      return ListTile(
                        leading: Icon(isGave ? Icons.north_east : Icons.south_west,
                            color: isGave ? theme.colorScheme.error : green),
                        title: Text('${isGave ? 'أعطيت' : 'أخذت'} ${Fmt.money(e.amount, _currency)}'),
                        subtitle: Text([
                          Fmt.date(e.date),
                          if (e.note.isNotEmpty) e.note,
                          if (e.dueDate != null) 'السداد ${Fmt.date(e.dueDate!)}',
                        ].join(' • ')),
                        onTap: () => _edit(e),
                        onLongPress: () => _deleteEntry(e),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                        foregroundColor: theme.colorScheme.onError,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () => _add(EntryKind.gave),
                      icon: const Icon(Icons.north_east),
                      label: const Text('أعطيت'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () => _add(EntryKind.got),
                      icon: const Icon(Icons.south_west),
                      label: const Text('أخذت'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
