import 'dart:io';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

import '../data/models.dart';

/// في الوضع الداكن نفتّح الألوان قليلًا حتى تُقرأ على الخلفية الداكنة.
Color vivid(Color c) => Brand.isDark ? Color.lerp(c, Colors.white, .3)! : c;

Color get expenseColor => vivid(const Color(0xFFE03131));
Color get incomeColor => vivid(const Color(0xFF2F9E44));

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
    decoration: BoxDecoration(color: color.withValues(alpha: Brand.isDark ? .26 : .14), borderRadius: BorderRadius.circular(size * .32)),
    child: Icon(icon, color: vivid(color), size: size * .55),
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
      foregroundColor: Brand.onMint,
      backgroundImage: has ? FileImage(f) : null,
      child: has
          ? null
          : Text(name.isEmpty ? '?' : name.characters.first, style: TextStyle(fontSize: radius * .8, fontWeight: FontWeight.w800)),
    );
  }
}

/// تقدّم نحو هدف: شريط بعلامة عند المنتصف، والنسبة، وكم ينقصك.
class GoalProgress extends StatelessWidget {
  const GoalProgress({super.key, required this.done, required this.target, required this.color, this.compact = false});
  final double done;
  final double target;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = target <= 0 ? 0.0 : (done / target).clamp(0, 1).toDouble();
    final pct = (p * 100).floor();
    final left = (target - done).clamp(0, double.infinity).toDouble();
    final c = vivid(color);
    final bar = LayoutBuilder(
      builder: (context, box) => Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: p, color: c, backgroundColor: c.withValues(alpha: .18), minHeight: compact ? 7 : 12),
          ),
          // علامة المنتصف
          PositionedDirectional(
            start: box.maxWidth / 2 - 1,
            top: -3,
            child: Container(width: 2, height: compact ? 13 : 18, color: p >= .5 ? Colors.white : Brand.inkSoft),
          ),
        ],
      ),
    );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bar,
          const SizedBox(height: 4),
          Text(
            p >= 1 ? tr('اكتمل 🎉', 'Done 🎉') : tr('$pct% · ينقصك ${Fmt.money(left)}', '$pct% · ${Fmt.money(left)} to go'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.bodySmall,
          ),
        ],
      );
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('$pct%', style: t.headlineSmall?.copyWith(color: c, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text(p >= 1 ? tr('اكتمل الهدف', 'Goal reached') : tr('ينقصك ${Fmt.money(left)}', '${Fmt.money(left)} to go'), style: t.titleMedium),
              ],
            ),
            const SizedBox(height: 10),
            bar,
            const SizedBox(height: 6),
            Row(
              children: [
                Text('0', style: t.bodySmall),
                const Spacer(),
                Text('50%', style: t.bodySmall?.copyWith(fontWeight: p >= .5 ? FontWeight.w800 : null)),
                const Spacer(),
                Text(Fmt.money(target), style: t.bodySmall),
              ],
            ),
            if (p >= .5 && p < 1) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.arrow_upward_rounded, color: c),
                  const SizedBox(width: 4),
                  Expanded(child: Text(tr('تجاوزت نصف الطريق، واصل!', 'You are past halfway, keep going!'), style: t.titleSmall?.copyWith(color: c))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// احتفال صغير: نافذة بقصاصات ملونة ورسالة.
Future<void> celebrate(BuildContext context, String title, String message) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const Positioned.fill(child: _Confetti()),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🎉', style: TextStyle(fontSize: 54)),
                const SizedBox(height: 8),
                Text(title, textAlign: TextAlign.center, style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(message, textAlign: TextAlign.center, style: Theme.of(ctx).textTheme.bodyLarge),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('شكرًا', 'Thanks'))),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Confetti extends StatefulWidget {
  const _Confetti();

  @override
  State<_Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<_Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(animation: _c, builder: (context, _) => CustomPaint(painter: _ConfettiPainter(_c.value))),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);
  final double t;
  static const _colors = [Color(0xFFF59F00), Color(0xFF2F9E44), Color(0xFF1C7ED6), Color(0xFFE64980), Color(0xFF7950F2)];

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < 46; i++) {
      final x = rnd.nextDouble() * size.width;
      final speed = .6 + rnd.nextDouble() * .8;
      final y = -20 + (size.height + 40) * ((t * speed + rnd.nextDouble() * .3) % 1.2);
      final paint = Paint()..color = _colors[i % _colors.length].withValues(alpha: (1 - t).clamp(.25, 1));
      canvas.save();
      canvas.translate(x + math.sin(t * 8 + i) * 8, y);
      canvas.rotate(t * 6 + i);
      canvas.drawRect(const Rect.fromLTWH(-4, -2, 8, 4), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// سطر يكلم المستخدم، مع أيقونة مبتسمة.
class FriendlyNote extends StatelessWidget {
  const FriendlyNote({super.key, required this.text, this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      onTap: onTap,
      leading: CircleAvatar(backgroundColor: Brand.mint, child: Icon(Icons.sentiment_satisfied_alt_rounded, color: Brand.onMint)),
      title: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
  );
}
