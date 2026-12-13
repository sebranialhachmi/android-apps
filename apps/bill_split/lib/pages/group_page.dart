import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import 'expense_sheet.dart';

class GroupPage extends StatefulWidget {
  const GroupPage({super.key, required this.group, required this.onChanged});
  final Group group;
  final Future<void> Function() onChanged;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  Group get g => widget.group;

  Future<void> _edit([Expense? e]) async {
    final r = await showExpenseSheet(context, group: g, initial: e);
    if (r == null) return;
    setState(() {
      if (e == null) {
        g.expenses.insert(0, r);
      } else {
        final i = g.expenses.indexOf(e);
        g.expenses[i] = r;
      }
    });
    await widget.onChanged();
  }

  Future<void> _delete(Expense e) async {
    setState(() => g.expenses.remove(e));
    await widget.onChanged();
  }

  Future<void> _addMember() async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('إضافة شخص'),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(labelText: 'الاسم')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('إضافة')),
        ],
      ),
    );
    if (ok != true || c.text.trim().isEmpty) return;
    setState(() => g.members.add(c.text.trim()));
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final bal = g.balances();
    final transfers = g.settle();
    final scheme = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 2,
      child: AdScaffold(
        appBar: AppBar(
          title: Text(g.name),
          actions: [
            IconButton(tooltip: 'إضافة شخص', icon: const Icon(Icons.person_add_alt), onPressed: _addMember),
            IconButton(
              tooltip: 'مشاركة التسوية',
              icon: const Icon(Icons.share),
              onPressed: () => SharePlus.instance.share(ShareParams(text: g.summaryText())),
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'المصاريف'), Tab(text: 'من على من')]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _edit(),
          icon: const Icon(Icons.add),
          label: const Text('مصروف'),
        ),
        body: TabBarView(children: [
          g.expenses.isEmpty
              ? const EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'لا مصاريف بعد',
                  subtitle: 'سجّل كل مصروف: كم، ومن دفع، وبين من يُقسم.',
                )
              : ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
                  Card(
                    color: scheme.primaryContainer,
                    child: ListTile(title: const Text('المجموع'), trailing: Text(Fmt.money(g.total, g.currency))),
                  ),
                  for (final e in g.expenses)
                    Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: scheme.errorContainer,
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: const Icon(Icons.delete_outline),
                      ),
                      onDismissed: (_) => _delete(e),
                      child: Card(
                        child: ListTile(
                          title: Text(e.title.isEmpty ? 'مصروف' : e.title),
                          subtitle: Text(
                              'دفع ${g.members[e.payer]} · بين ${e.among.length == g.members.length ? 'الجميع' : '${e.among.length} أشخاص'}'),
                          trailing: Text(Fmt.money(e.amount, g.currency)),
                          onTap: () => _edit(e),
                        ),
                      ),
                    ),
                ]),
          ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
            for (var i = 0; i < g.members.length; i++)
              ListTile(
                leading: CircleAvatar(child: Text(g.members[i].characters.first)),
                title: Text(g.members[i]),
                trailing: Text(
                  bal[i].abs() < 0.01 ? 'متساوٍ' : '${bal[i] > 0 ? 'له' : 'عليه'} ${Fmt.money(bal[i].abs(), g.currency)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: bal[i] < -0.01 ? scheme.error : (bal[i] > 0.01 ? Colors.green.shade700 : null),
                  ),
                ),
              ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('التسوية بأقل عدد تحويلات', style: Theme.of(context).textTheme.titleMedium),
            ),
            if (transfers.isEmpty) const ListTile(title: Text('لا أحد عليه شيء.')),
            for (final t in transfers)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.arrow_back),
                  title: Text('${g.members[t.from]} يدفع لـ ${g.members[t.to]}'),
                  trailing: Text(Fmt.money(t.amount, g.currency), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            const Padding(
              padding: EdgeInsets.all(8),
              child: Text('التطبيق يحسب فقط ولا يحوّل أي أموال.', style: TextStyle(fontSize: 12)),
            ),
          ]),
        ]),
      ),
    );
  }
}
