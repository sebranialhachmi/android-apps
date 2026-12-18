import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import '../shopping.dart';
import 'list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final List<ShopList> _lists = widget.store.readList('lists').map(ShopList.fromJson).toList();

  Future<void> _save() => widget.store.writeList('lists', _lists.map((e) => e.toJson()).toList());

  Future<String?> _askName({String initial = ''}) {
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(initial.isEmpty ? 'قائمة جديدة' : 'تعديل الاسم'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'مثال: مقاضي الأسبوع'),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text.trim()), child: const Text('حفظ')),
        ],
      ),
    );
  }

  Future<void> _new() async {
    final name = await _askName();
    if (name == null || name.isEmpty) return;
    final l = ShopList(id: newId(), name: name);
    setState(() => _lists.insert(0, l));
    await _save();
    if (mounted) await _open(l);
  }

  Future<void> _open(ShopList l) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ListPage(list: l, onChanged: _save)));
    setState(() {});
  }

  Future<void> _menu(ShopList l, String action) async {
    switch (action) {
      case 'rename':
        final n = await _askName(initial: l.name);
        if (n != null && n.isNotEmpty) setState(() => l.name = n);
      case 'copy':
        setState(() => _lists.insert(
              0,
              ShopList(id: newId(), name: '${l.name} (نسخة)', items: [
                for (final i in l.items) Item(id: newId(), name: i.name, qty: i.qty, price: i.price),
              ]),
            ));
      case 'delete':
        if (!await confirmDialog(context, title: 'حذف "${l.name}"؟', destructive: true, confirmText: 'حذف')) return;
        setState(() => _lists.remove(l));
    }
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final open = _lists.fold(0, (a, l) => a + l.items.length - l.doneCount);
    return AdScaffold(
      appBar: AppBar(title: Text(appConfig.appName), actions: [SettingsButton(config: appConfig)]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _new,
        icon: const Icon(Icons.add_rounded),
        label: const Text('قائمة جديدة'),
      ),
      body: _lists.isEmpty
          ? ListView(padding: const EdgeInsets.all(16), children: const [
              EmptyState(
                icon: Icons.shopping_basket_rounded,
                title: 'ابدأ أول قائمة',
                subtitle: 'اضغط "قائمة جديدة" واكتب اللي تحتاجه من السوق.',
              ),
            ])
          : ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
              HeroCard(
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('باقي تشتريه', style: t.titleSmall?.copyWith(color: Colors.white70)),
                      Text('$open غرض', style: t.headlineMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                    ]),
                  ),
                  const Icon(Icons.shopping_cart_rounded, color: Colors.white54, size: 48),
                ]),
              ),
              const SizedBox(height: 16),
              for (final l in _lists)
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _open(l),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                      child: Row(children: [
                        SizedBox.square(
                          dimension: 46,
                          child: Stack(alignment: Alignment.center, children: [
                            CircularProgressIndicator(value: l.progress, strokeWidth: 5, backgroundColor: Brand.mint),
                            Text('${l.doneCount}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ]),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                            Text(
                              l.items.isEmpty
                                  ? 'فاضية'
                                  : '${l.doneCount} من ${l.items.length}${l.total > 0 ? ' · ${Fmt.money(l.total)}' : ''}',
                              style: t.bodyMedium?.copyWith(color: Brand.inkSoft),
                            ),
                          ]),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (a) => _menu(l, a),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'rename', child: Text('تعديل الاسم')),
                            PopupMenuItem(value: 'copy', child: Text('نسخ القائمة')),
                            PopupMenuItem(value: 'delete', child: Text('حذف')),
                          ],
                        ),
                      ]),
                    ),
                  ),
                ),
            ]),
    );
  }
}
