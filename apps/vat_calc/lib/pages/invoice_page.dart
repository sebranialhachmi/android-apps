import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../vat.dart';

class InvoicePage extends StatefulWidget {
  const InvoicePage({super.key, required this.rate});
  final double rate;

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  final _items = <InvoiceItem>[];
  double _discount = 0;

  Future<void> _addItem([InvoiceItem? existing]) async {
    final name = TextEditingController(text: existing?.name);
    final price = TextEditingController(text: existing == null ? '' : Fmt.number(existing.price));
    final qty = TextEditingController(text: existing == null ? '1' : Fmt.number(existing.qty));
    var incl = existing?.priceIncludesVat ?? false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(existing == null ? 'صنف جديد' : 'تعديل الصنف'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name, decoration: const InputDecoration(labelText: 'اسم الصنف')),
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'سعر الوحدة', suffixText: 'ر.س'),
              ),
              TextField(
                controller: qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'الكمية'),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('السعر شامل الضريبة'),
                value: incl,
                onChanged: (v) => set(() => incl = v ?? false),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
          ],
        ),
      ),
    );
    final p = Fmt.parse(price.text);
    final q = Fmt.parse(qty.text) ?? 1;
    if (ok != true || p == null || p <= 0) return;
    setState(() {
      if (existing != null) {
        existing
          ..name = name.text.trim()
          ..price = p
          ..qty = q
          ..priceIncludesVat = incl;
      } else {
        _items.add(InvoiceItem(
            name: name.text.trim().isEmpty ? 'صنف ${_items.length + 1}' : name.text.trim(),
            price: p,
            qty: q,
            priceIncludesVat: incl));
      }
    });
  }

  String _text(InvoiceTotals t) {
    final b = StringBuffer();
    for (final i in _items) {
      b.writeln('${i.name} × ${Fmt.number(i.qty)}: ${Fmt.money(i.line(widget.rate).gross)}');
    }
    if (_discount > 0) b.writeln('خصم: ${Fmt.money(_discount)}');
    b
      ..writeln('قبل الضريبة: ${Fmt.money(t.net)}')
      ..writeln('الضريبة ${Fmt.number(widget.rate * 100)}%: ${Fmt.money(t.vat)}')
      ..write('الإجمالي: ${Fmt.money(t.gross)}');
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final t = InvoiceTotals.of(_items, widget.rate, discount: _discount);
    return AdScaffold(
      appBar: AppBar(
        title: const Text('فاتورة بعدة أصناف'),
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              tooltip: 'مشاركة',
              icon: const Icon(Icons.share),
              onPressed: () => SharePlus.instance.share(ShareParams(text: _text(t))),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addItem(),
        icon: const Icon(Icons.add),
        label: const Text('صنف'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(12, 8, 12, 96), children: [
        if (_items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('أضف الأصناف لتحسب الإجمالي والضريبة معًا.', textAlign: TextAlign.center),
          ),
        for (final i in _items)
          Card(
            child: ListTile(
              title: Text('${i.name} × ${Fmt.number(i.qty)}'),
              subtitle: Text(i.priceIncludesVat ? 'السعر شامل الضريبة' : 'السعر قبل الضريبة'),
              trailing: Text(Fmt.money(i.line(widget.rate).gross)),
              onTap: () => _addItem(i),
              onLongPress: () => setState(() => _items.remove(i)),
            ),
          ),
        if (_items.isNotEmpty) ...[
          TextField(
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'خصم قبل الضريبة (اختياري)', suffixText: 'ر.س'),
            onChanged: (v) => setState(() => _discount = Fmt.parse(v) ?? 0),
          ),
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('قبل الضريبة: ${Fmt.money(t.net)}'),
                Text('الضريبة: ${Fmt.money(t.vat)}'),
                const Divider(),
                Text('الإجمالي: ${Fmt.money(t.gross)}',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              ]),
            ),
          ),
          const Text('اضغط مطولًا على صنف لحذفه.', style: TextStyle(fontSize: 12)),
        ],
      ]),
    );
  }
}
