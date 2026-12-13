import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';
import 'eos_page.dart';
import 'gosi_page.dart';
import 'vat_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _open(BuildContext context, Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    // الرجوع من حاسبة استراحة طبيعية؛ الخدمة نفسها تحدّ من تكرار الإعلان.
    AdsService.instance.showInterstitialAtBreak();
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.work_history_outlined, 'مكافأة نهاية الخدمة', 'حسب نظام العمل، مع حالات الاستقالة', const EosPage()),
      (Icons.receipt_long_outlined, 'ضريبة القيمة المضافة 15%', 'إضافة الضريبة أو استخراجها من السعر', const VatPage()),
      (Icons.account_balance_outlined, 'التأمينات وصافي الراتب', 'نصيب الموظف وصاحب العمل، النظام القديم والجديد', const GosiPage()),
    ];
    return AdScaffold(
      appBar: AppBar(
        title: Text(appConfig.appName),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutSettingsPage(config: appConfig)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (final it in items)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Icon(it.$1, size: 32),
                title: Text(it.$2, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(it.$3),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => _open(context, it.$4),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(appConfig.disclaimer!, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
