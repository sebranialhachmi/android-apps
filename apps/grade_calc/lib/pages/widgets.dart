import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../grades.dart';

/// بطاقة النتيجة أعلى كل حاسبة.
class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.title, required this.value, required this.subtitle, this.extra});
  final String title;
  final String value;
  final String subtitle;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 4),
          Text(value, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: t.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
          Text(subtitle, textAlign: TextAlign.center, style: t.titleSmall?.copyWith(color: Colors.white)),
          if (extra != null) ...[const SizedBox(height: 8), extra!],
        ],
      ),
    );
  }
}

/// حقل نقطة من 20 أو من 100.
class NoteField extends StatelessWidget {
  const NoteField({super.key, required this.value, required this.onChanged, this.max = 20, this.hint = '--'});
  final double? value;
  final ValueChanged<double?> onChanged;
  final double max;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      child: TextFormField(
        initialValue: value == null ? '' : fmt2(value!),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        decoration: InputDecoration(hintText: hint, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10)),
        onChanged: (v) {
          final d = double.tryParse(v.replaceAll(',', '.'));
          onChanged(d?.clamp(0, max).toDouble());
        },
      ),
    );
  }
}

/// سطر مادة: الاسم والمعامل والنقطة.
class SubjectRow extends StatelessWidget {
  const SubjectRow({super.key, required this.subject, required this.onChanged, this.onEditCoef, this.onDelete});
  final Subject subject;
  final VoidCallback onChanged;
  final VoidCallback? onEditCoef;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final s = subject;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        child: Row(
          children: [
            if (s.optional)
              Checkbox(
                value: s.enabled,
                onChanged: (v) {
                  s.enabled = v ?? false;
                  onChanged();
                },
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: t.bodyLarge?.copyWith(color: s.enabled ? null : Colors.black38)),
                  InkWell(
                    onTap: onEditCoef,
                    child: Text(
                      s.bonusOnly ? 'بلا معامل: تُضاف النقاط فوق 10' : 'المعامل ${fmt2(s.coef)}${onEditCoef != null ? ' ✎' : ''}',
                      style: t.bodySmall?.copyWith(color: Brand.green),
                    ),
                  ),
                ],
              ),
            ),
            if (s.enabled)
              NoteField(
                value: s.note,
                onChanged: (v) {
                  s.note = v;
                  onChanged();
                },
              ),
            if (onDelete != null) IconButton(icon: const Icon(Icons.close_rounded, size: 20), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

Future<double?> askCoef(BuildContext context, double current) async {
  final c = TextEditingController(text: fmt2(current));
  return showDialog<double>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('المعامل'),
      content: TextField(
        controller: c,
        autofocus: true,
        textAlign: TextAlign.center,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(ctx, double.tryParse(c.text.replaceAll(',', '.'))), child: const Text('حفظ')),
      ],
    ),
  );
}
