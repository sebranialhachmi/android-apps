import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../config.dart';
import '../vat.dart';
import 'invoice_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _amount = TextEditingController();
  late bool _extract = widget.store.getBool('extract');
  late double _rate = double.tryParse(widget.store.getString('rate') ?? '') ?? defaultVatRate();
  late List<Map<String, dynamic>> _history = widget.store.readList('history');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  VatLine get _result {
    final v = Fmt.parse(_amount.text) ?? 0;
    return _extract ? extractVat(v, _rate) : addVat(v, _rate);
  }

  String _summary(VatLine r) =>
      'قبل الضريبة: ${Fmt.money(r.net)}\nالضريبة (${Fmt.number(_rate * 100)}%): ${Fmt.money(r.vat)}\nالإجمالي: ${Fmt.money(r.gross)}';

  Future<void> _save() async {
    final v = Fmt.parse(_amount.text);
    if (v == null || v <= 0) return;
    final r = _result;
    _history.insert(0, {'net': r.net, 'vat': r.vat, 'rate': _rate, 'at': DateTime.now().toIso8601String()});
    if (_history.length > 30) _history = _history.sublist(0, 30);
    await widget.store.writeList('history', _history);
    setState(() {});
  }

  Future<void> _copy() async {
    await _save();
    await Clipboard.setData(ClipboardData(text: _summary(_result)));
    if (mounted) showSnack(context, 'نُسخت النتيجة');
  }

  Future<void> _share() async {
    await _save();
    await SharePlus.instance.share(ShareParams(text: _summary(_result)));
  }

  Future<void> _pickRate() async {
    final r = await showDialog<double>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('نسبة الضريبة'),
        children: [
          for (final e in vatRates.entries)
            SimpleDialogOption(onPressed: () => Navigator.pop(c, e.key), child: Text(e.value)),
          SimpleDialogOption(
            onPressed: () async {
              final t = TextEditingController();
              final v = await showDialog<double>(
                context: c,
                builder: (d) => AlertDialog(
                  title: const Text('نسبة أخرى %'),
                  content: TextField(controller: t, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d), child: const Text('إلغاء')),
                    FilledButton(onPressed: () => Navigator.pop(d, (Fmt.parse(t.text) ?? 0) / 100), child: const Text('حفظ')),
                  ],
                ),
              );
              if (c.mounted) Navigator.pop(c, v);
            },
            child: const Text('نسبة أخرى…'),
          ),
        ],
      ),
    );
    if (r == null) return;
    await widget.store.setString('rate', '$r');
    setState(() => _rate = r);
  }

  @override
  Widget build(BuildContext context) {
    final r = _result;
    final scheme = Theme.of(context).colorScheme;
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => AboutSettingsPage(config: appConfig))),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GlideSegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('إضافة الضريبة')),
            ButtonSegment(value: true, label: Text('استخراج الضريبة')),
          ],
          selected: {_extract},
          onSelectionChanged: (s) {
            widget.store.setBool('extract', s.first);
            setState(() => _extract = s.first);
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: Theme.of(context).textTheme.headlineSmall,
          decoration: InputDecoration(
            labelText: _extract ? 'المبلغ شامل الضريبة' : 'المبلغ قبل الضريبة',
            suffixText: 'ر.س',
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 8),
        ActionChip(
          avatar: const Icon(Icons.percent, size: 18),
          label: Text('النسبة: ${Fmt.number(_rate * 100)}%'),
          onPressed: _pickRate,
        ),
        const SizedBox(height: 12),
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              _Row('قبل الضريبة', Fmt.money(r.net)),
              _Row('الضريبة', Fmt.money(r.vat)),
              const Divider(),
              _Row('الإجمالي', Fmt.money(r.gross), big: true),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(onPressed: _copy, icon: const Icon(Icons.copy), label: const Text('نسخ')),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(onPressed: _share, icon: const Icon(Icons.share), label: const Text('مشاركة')),
          ),
        ]),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.receipt_long),
          label: const Text('فاتورة بعدة أصناف'),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => InvoicePage(rate: _rate)));
            AdsService.instance.showInterstitialAtBreak();
          },
        ),
        if (_history.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(children: [
            const Expanded(child: Text('آخر الحسابات', style: TextStyle(fontWeight: FontWeight.bold))),
            TextButton(
              onPressed: () async {
                _history = [];
                await widget.store.writeList('history', _history);
                setState(() {});
              },
              child: const Text('مسح'),
            ),
          ]),
          for (final h in _history.take(10))
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(Fmt.money(((h['net'] as num) + (h['vat'] as num)).toDouble())),
              subtitle: Text(
                  'قبل الضريبة ${Fmt.money((h['net'] as num).toDouble())} · ضريبة ${Fmt.money((h['vat'] as num).toDouble())}'),
            ),
        ],
        const SizedBox(height: 12),
        Text(appConfig.disclaimer!, style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.big = false});
  final String label;
  final String value;
  final bool big;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: big ? 18 : 15))),
          Text(value, style: TextStyle(fontSize: big ? 26 : 17, fontWeight: FontWeight.bold)),
        ]),
      );
}
