import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../calcs.dart';
import 'common.dart';

class EosPage extends StatefulWidget {
  const EosPage({super.key});

  @override
  State<EosPage> createState() => _EosPageState();
}

class _EosPageState extends State<EosPage> {
  final _wage = TextEditingController();
  DateTime? _start;
  DateTime _end = DateTime.now();
  EndReason _reason = EndReason.contractEnd;

  @override
  void dispose() {
    _wage.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(1970),
        lastDate: DateTime(2100),
      );

  String _duration(double years) {
    final totalDays = (years * 365).round();
    final y = totalDays ~/ 365;
    final rem = totalDays % 365;
    final m = rem ~/ 30;
    final d = rem % 30;
    return '$y سنة و$m شهر و$d يوم';
  }

  @override
  Widget build(BuildContext context) {
    final wage = readMoney(_wage);
    final start = _start;
    final years = start == null ? 0.0 : serviceYears(start, _end);
    final r = endOfService(monthlyWage: wage, years: years, reason: _reason);
    final factorLabel = switch (r.factor) {
      1 => 'كاملة',
      0 => 'لا يستحق (أقل من سنتين)',
      _ when r.factor < 0.5 => 'الثلث',
      _ => 'الثلثان',
    };
    return AdScaffold(
      appBar: AppBar(title: const Text('مكافأة نهاية الخدمة')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        MoneyField(
          controller: _wage,
          label: 'آخر أجر شهري',
          helper: 'الأجر الفعلي: الأساسي مع البدلات الثابتة حسب عقدك',
          onChanged: (_) => setState(() {}),
        ),
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () async {
                final d = await _pick(_start ?? DateTime(_end.year - 3, _end.month, _end.day));
                if (d != null) setState(() => _start = d);
              },
              child: Text(start == null ? 'تاريخ المباشرة' : 'من ${Fmt.date(start)}'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: () async {
                final d = await _pick(_end);
                if (d != null) setState(() => _end = d);
              },
              child: Text('إلى ${Fmt.date(_end)}'),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        DropdownButtonFormField<EndReason>(
          initialValue: _reason,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'سبب انتهاء العلاقة'),
          items: [
            for (final e in EndReason.values)
              DropdownMenuItem(value: e, child: Text(endReasonLabels[e]!, overflow: TextOverflow.ellipsis)),
          ],
          onChanged: (v) => setState(() => _reason = v ?? EndReason.contractEnd),
        ),
        const SizedBox(height: 16),
        if (start == null || wage <= 0)
          const Text('أدخل الأجر وتاريخ المباشرة لتظهر النتيجة.')
        else
          ResultCard(
            title: 'المكافأة المستحقة تقريبًا',
            value: Fmt.money(r.award),
            rows: [
              ('مدة الخدمة', _duration(years)),
              ('المكافأة الكاملة', Fmt.money(r.fullAward)),
              ('النسبة المستحقة', factorLabel),
            ],
          ),
        const Disclaimer(
          extra: 'لا تشمل الحاسبة حالات الفصل وفق المادة 80، ولا ما يتفق عليه في العقد بمزايا أعلى.',
        ),
      ]),
    );
  }
}
