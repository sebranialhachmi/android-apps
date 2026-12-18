import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../loan.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key, required this.result});
  final LoanResult result;

  @override
  Widget build(BuildContext context) {
    final rows = schedule(result.principal, result.installment, result.months);
    final t = Theme.of(context).textTheme;
    return AdScaffold(
      appBar: AppBar(title: const Text('جدول السداد')),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        itemCount: rows.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
              child: Text(
                'الربح محسوب على الرصيد المتبقي بالنسبة الفعلية، فيكون أكبر في الأشهر الأولى.',
                style: t.bodySmall?.copyWith(color: Brand.inkSoft),
              ),
            );
          }
          final r = rows[i - 1];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Brand.mint,
                child: Text('${r.month}', style: const TextStyle(color: Brand.greenDark, fontWeight: FontWeight.w800, fontSize: 13)),
              ),
              title: Text('أصل ${Fmt.money(r.principal)} · ربح ${Fmt.money(r.profit)}'),
              subtitle: Text('المتبقي ${Fmt.money(r.balance)}'),
              trailing: Text(Fmt.number(r.payment), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          );
        },
      ),
    );
  }
}
