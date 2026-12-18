import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../shopping.dart';

class ListPage extends StatefulWidget {
  const ListPage({super.key, required this.list, required this.onChanged});
  final ShopList list;
  final Future<void> Function() onChanged;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  ShopList get l => widget.list;

  void _changed() {
    setState(() {});
    widget.onChanged();
  }

  void _add([String? text]) {
    final raw = text ?? _input.text;
    if (raw.trim().isEmpty) return;
    final (name, qty) = parseQuick(raw);
    final existing = l.items.where((i) => !i.done && i.name == name).firstOrNull;
    if (existing != null) {
      existing.qty += qty;
    } else {
      l.items.add(Item(id: newId(), name: name, qty: qty));
    }
    _input.clear();
    _changed();
  }

  Future<void> _edit(Item item) async {
    final name = TextEditingController(text: item.name);
    final qty = TextEditingController(text: Fmt.number(item.qty));
    final price = TextEditingController(text: item.price == 0 ? '' : Fmt.number(item.price));
    final res = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(c).bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(controller: name, decoration: const InputDecoration(labelText: 'الغرض')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'الكمية'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'سعر الحبة', suffixText: 'ر.س'),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            TextButton.icon(
              onPressed: () => Navigator.pop(c, 'delete'),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('حذف'),
            ),
            const Spacer(),
            FilledButton(onPressed: () => Navigator.pop(c, 'save'), child: const Text('حفظ')),
          ]),
        ]),
      ),
    );
    if (res == 'delete') {
      l.items.remove(item);
    } else if (res == 'save') {
      if (name.text.trim().isNotEmpty) item.name = name.text.trim();
      item.qty = Fmt.parse(qty.text) ?? item.qty;
      item.price = Fmt.parse(price.text) ?? 0;
    } else {
      return;
    }
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final have = l.items.map((i) => i.name).toSet();
    final sugg = suggestions.where((s) => !have.contains(s)).take(12).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.name),
        actions: [
          if (l.doneCount > 0)
            IconButton(
              tooltip: 'حذف المشترى',
              icon: const Icon(Icons.cleaning_services_rounded),
              onPressed: () {
                l.clearDone();
                _changed();
              },
            ),
          IconButton(
            tooltip: 'مشاركة',
            icon: const Icon(Icons.share_rounded),
            onPressed: l.items.isEmpty ? null : () => SharePlus.instance.share(ShareParams(text: l.shareText(appConfig.appName))),
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _input,
            focusNode: _focus,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: 'أضف غرض… (مثال: طماطم 2)',
              prefixIcon: const Icon(Icons.add_shopping_cart_rounded),
              suffixIcon: IconButton(icon: const Icon(Icons.send_rounded), onPressed: _add),
            ),
            onSubmitted: (_) {
              _add();
              _focus.requestFocus();
            },
          ),
        ),
        if (sugg.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final s in sugg)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ActionChip(label: Text(s), onPressed: () => _add(s)),
                  ),
              ],
            ),
          ),
        Expanded(
          child: l.items.isEmpty
              ? const EmptyState(icon: Icons.list_alt_rounded, title: 'القائمة فاضية', subtitle: 'اكتب الغرض فوق أو اختر من الاقتراحات.')
              : ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
                  for (final i in l.sorted)
                    Dismissible(
                      key: ValueKey(i.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: AlignmentDirectional.centerEnd,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: scheme.errorContainer,
                        child: Icon(Icons.delete_rounded, color: scheme.onErrorContainer),
                      ),
                      onDismissed: (_) {
                        l.items.remove(i);
                        _changed();
                      },
                      child: Card(
                        child: CheckboxListTile(
                          value: i.done,
                          onChanged: (v) {
                            i.done = v ?? false;
                            _changed();
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            i.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: i.done ? TextDecoration.lineThrough : null,
                              color: i.done ? Brand.inkSoft : null,
                            ),
                          ),
                          subtitle: i.qty == 1 && i.price == 0
                              ? null
                              : Text([
                                  if (i.qty != 1) 'الكمية ${Fmt.number(i.qty)}',
                                  if (i.price > 0) Fmt.money(i.total),
                                ].join(' · ')),
                          secondary: IconButton(icon: const Icon(Icons.edit_rounded), onPressed: () => _edit(i)),
                        ),
                      ),
                    ),
                ]),
        ),
        if (l.total > 0)
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              color: Brand.mintSoft,
              child: Row(children: [
                Expanded(child: Text('المجموع ${Fmt.money(l.total)}', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                Flexible(child: Text('الباقي ${Fmt.money(l.remainingTotal)}', style: t.bodyMedium)),
              ]),
            ),
          ),
      ]),
    );
  }
}
