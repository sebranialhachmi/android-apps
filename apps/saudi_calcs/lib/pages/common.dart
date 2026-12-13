import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../config.dart';

/// حقل رقمي يقبل الأرقام العربية والإنجليزية.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.label,
    this.helper,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helper;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, helperText: helper, suffixText: 'ر.س'),
          onChanged: onChanged,
        ),
      );
}

double readMoney(TextEditingController c) => Fmt.parse(c.text) ?? 0;

/// بطاقة النتيجة: سطر رئيسي كبير ثم تفاصيل.
class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.title, required this.value, this.rows = const []});

  final String title;
  final String value;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: TextStyle(color: scheme.onPrimaryContainer)),
          const SizedBox(height: 4),
          FittedBox(
            alignment: AlignmentDirectional.centerStart,
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer)),
          ),
          if (rows.isNotEmpty) const Divider(height: 24),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(child: Text(r.$1)),
                Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w600)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key, this.extra});
  final String? extra;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          [?extra, appConfig.disclaimer!].join('\n'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
}

String pct(double r) => '${Fmt.number(r * 100)}%';
