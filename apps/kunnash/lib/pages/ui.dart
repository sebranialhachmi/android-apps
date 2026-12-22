import 'dart:io';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/models.dart';

const expenseColor = Color(0xFFE03131);
const incomeColor = Color(0xFF2F9E44);

String monthName(DateTime m) {
  const ar = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
  const en = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
  return '${(CoreLang.isEn ? en : ar)[m.month - 1]} ${m.year}';
}

String dayLabel(DateTime d, DateTime now) {
  final a = DateTime(d.year, d.month, d.day), b = DateTime(now.year, now.month, now.day);
  final diff = b.difference(a).inDays;
  if (diff == 0) return tr('اليوم', 'Today');
  if (diff == 1) return tr('أمس', 'Yesterday');
  return Fmt.date(d);
}

/// أيقونة دائرية بلون الفئة.
class ColorBadge extends StatelessWidget {
  const ColorBadge({super.key, required this.icon, required this.color, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(size * .32)),
    child: Icon(icon, color: color, size: size * .55),
  );
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.size = 42});
  final TxnCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => ColorBadge(icon: category.iconData, color: category.colorValue, size: size);
}

/// حلقة توزيع المصاريف حسب الفئة.
class Donut extends StatelessWidget {
  const Donut({super.key, required this.parts, this.size = 150, this.center});
  final List<(Color, double)> parts;
  final double size;
  final Widget? center;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _DonutPainter(parts, Brand.mint),
      child: Center(child: center),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.parts, this.track);
  final List<(Color, double)> parts;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * .14;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final total = parts.fold(0.0, (a, e) => a + e.$2);
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    if (total <= 0) return;
    var start = -math.pi / 2;
    const gap = .025;
    for (final (c, v) in parts) {
      final sweep = v / total * math.pi * 2;
      canvas.drawArc(r, start + (parts.length > 1 ? gap / 2 : 0), math.max(0, sweep - (parts.length > 1 ? gap : 0)), false, p..color = c);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

/// حقل مبلغ كبير.
class AmountField extends StatelessWidget {
  const AmountField({super.key, required this.controller, this.label, this.autofocus = false, this.color});
  final TextEditingController controller;
  final String? label;
  final bool autofocus;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.w800),
    decoration: InputDecoration(labelText: label ?? tr('المبلغ', 'Amount'), suffixText: Fmt.currency),
  );
}

/// مبدّل الشهر: ‹ ديسمبر 2026 ›
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({super.key, required this.month, required this.onChanged});
  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrent = month.year == now.year && month.month == now.month;
    return Row(
      children: [
        IconButton(
          tooltip: tr('الشهر السابق', 'Previous month'),
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: () => onChanged(DateTime(month.year, month.month - 1)),
        ),
        Expanded(
          child: Text(monthName(month), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
        ),
        IconButton(
          tooltip: tr('الشهر التالي', 'Next month'),
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: isCurrent ? null : () => onChanged(DateTime(month.year, month.month + 1)),
        ),
      ],
    );
  }
}

/// سطر حركة مالية في القوائم.
class TxnTile extends StatelessWidget {
  const TxnTile({super.key, required this.txn, required this.category, this.potName, this.onTap});
  final Txn txn;
  final TxnCategory category;
  final String? potName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final income = txn.type.name == 'income';
    final sub = [if (txn.note.isNotEmpty) txn.note, if (potName != null) tr('من صندوق $potName', 'From $potName pot')].join(' · ');
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CategoryBadge(category),
        title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: sub.isEmpty ? null : Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          '${income ? '+' : '−'}${Fmt.money(txn.amount)}',
          style: TextStyle(fontWeight: FontWeight.w800, color: income ? incomeColor : expenseColor),
        ),
      ),
    );
  }
}

/// صورة المستخدم الشخصية، أو أول حرف من اسمه.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.name, this.photo, this.radius = 24});
  final String name;
  final String? photo;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final f = photo == null ? null : File(photo!);
    final has = f != null && f.existsSync();
    return CircleAvatar(
      radius: radius,
      backgroundColor: Brand.mint,
      foregroundColor: Brand.greenDeep,
      backgroundImage: has ? FileImage(f) : null,
      child: has
          ? null
          : Text(name.isEmpty ? '?' : name.characters.first, style: TextStyle(fontSize: radius * .8, fontWeight: FontWeight.w800)),
    );
  }
}
