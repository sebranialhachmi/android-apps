import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../calcs.dart';
import 'common.dart';

class VatPage extends StatefulWidget {
  const VatPage({super.key});

  @override
  State<VatPage> createState() => _VatPageState();
}

class _VatPageState extends State<VatPage> {
  final _amount = TextEditingController();
  bool _extract = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = readMoney(_amount);
    final r = _extract ? vatExtract(v) : vatAdd(v);
    return AdScaffold(
      appBar: AppBar(title: const Text('ضريبة القيمة المضافة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GlideSegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('إضافة الضريبة')),
            ButtonSegment(value: true, label: Text('استخراج الضريبة')),
          ],
          selected: {_extract},
          onSelectionChanged: (s) => setState(() => _extract = s.first),
        ),
        const SizedBox(height: 16),
        MoneyField(
          controller: _amount,
          label: _extract ? 'السعر شامل الضريبة' : 'السعر قبل الضريبة',
          onChanged: (_) => setState(() {}),
        ),
        ResultCard(
          title: _extract ? 'السعر قبل الضريبة' : 'السعر شامل الضريبة',
          value: Fmt.money(_extract ? r.net : r.gross),
          rows: [
            ('قيمة الضريبة (${pct(vatRate)})', Fmt.money(r.vat)),
            ('قبل الضريبة', Fmt.money(r.net)),
            ('شامل الضريبة', Fmt.money(r.gross)),
          ],
        ),
        const Disclaimer(),
      ]),
    );
  }
}
