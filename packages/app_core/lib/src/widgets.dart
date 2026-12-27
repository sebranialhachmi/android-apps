import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'prefs.dart';

import 'ads/banner_ad_slot.dart';
import 'app_config.dart';
import 'brand.dart';
import 'motion.dart';
import 'lang.dart';
import 'settings_page.dart';

/// صفحة عادية بترويسة خضراء متدرجة، وخلفية فاتحة بزخارف هادئة،
/// وبانر إعلاني ثابت في الأسفل (لا يغطي المحتوى).
class AdScaffold extends StatelessWidget {
  const AdScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.showBanner = true,
    this.bottomBar,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final bool showBanner;

  /// شريط تنقل سفلي (يظهر تحت الإعلان).
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return BrandBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar == null ? null : GradientAppBarFrame(child: appBar!),
        body: FadeSlideIn(child: body),
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomBar == null
            ? (showBanner ? const BannerAdSlot() : null)
            : Column(mainAxisSize: MainAxisSize.min, children: [if (showBanner) const BannerAdSlot(), bottomBar!]),
      ),
    );
  }
}

/// يلف أي AppBar بتدرج أخضر وزوايا سفلية دائرية.
class GradientAppBarFrame extends StatelessWidget implements PreferredSizeWidget {
  const GradientAppBarFrame({super.key, required this.child});

  final PreferredSizeWidget child;

  @override
  Size get preferredSize => child.preferredSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const radius = BorderRadius.vertical(bottom: Radius.circular(26));
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Brand.headerGradient,
        borderRadius: radius,
        boxShadow: [BoxShadow(color: Brand.green.withValues(alpha: .25), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            const Positioned.fill(child: CustomPaint(painter: HeaderBubbles())),
            Theme(
              data: theme.copyWith(appBarTheme: theme.appBarTheme.copyWith(backgroundColor: Colors.transparent)),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// دوائر بيضاء شفافة تزيّن الترويسات الخضراء.
class HeaderBubbles extends CustomPainter {
  const HeaderBubbles();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: .07);
    canvas.drawCircle(Offset(size.width * .08, size.height * .15), size.height * .9, p);
    canvas.drawCircle(Offset(size.width * .95, size.height * 1.05), size.height * .75, p);
    p.color = Colors.white.withValues(alpha: .05);
    canvas.drawCircle(Offset(size.width * .7, -size.height * .2), size.height * .6, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// خلفية التطبيق: أبيض مائل للنعناعي مع بقع خضراء خفيفة جدًا.
class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Brand.mintSoft, Brand.surface, Brand.mintSoft],
          stops: const [0, .55, 1],
        ),
      ),
      child: CustomPaint(painter: const _SoftBlobs(), child: child),
    );
  }
}

class _SoftBlobs extends CustomPainter {
  const _SoftBlobs();

  @override
  void paint(Canvas canvas, Size size) {
    void blob(Offset c, double r, double a) {
      final shader = RadialGradient(
        colors: [
          Brand.greenLight.withValues(alpha: a),
          Brand.greenLight.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: c, radius: r));
      canvas.drawCircle(c, r, Paint()..shader = shader);
    }

    blob(Offset(size.width * 1.05, size.height * .28), size.width * .55, .10);
    blob(Offset(-size.width * .1, size.height * .72), size.width * .6, .08);
    blob(Offset(size.width * .8, size.height * 1.02), size.width * .45, .07);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// دخول ناعم للمحتوى: ظهور تدريجي مع انزلاق بسيط للأعلى.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offset = 18,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offset;

  @override
  Widget build(BuildContext context) {
    final total = delay + duration;
    final start = total.inMilliseconds == 0 ? 0.0 : delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * offset), child: child),
      ),
    );
  }
}

/// بطاقة ملخص بتدرج أخضر ونص أبيض، تصلح لأعلى الصفحة (الإجمالي، النتيجة...).
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.onTap, this.color});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// لون مختلف عن لون التطبيق (اختياري).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Container(
      decoration: BoxDecoration(
        gradient: color == null ? Brand.headerGradient : Brand.gradientOf(color!),
        borderRadius: radius,
        boxShadow: Brand.softShadow(1.6),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                const Positioned.fill(child: CustomPaint(painter: HeaderBubbles())),
                Padding(
                  padding: padding,
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(color: Colors.white),
                    child: IconTheme.merge(
                      data: const IconThemeData(color: Colors.white),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// عنوان قسم مع شريط أخضر صغير.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 5,
          height: 20,
          decoration: BoxDecoration(gradient: Brand.headerGradient, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        ?trailing,
      ],
    );
  }
}

/// أيقونة داخل مربع نعناعي بزوايا دائرية، تصلح لبداية عناصر القوائم.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 44, this.color});
  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Brand.green;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.withValues(alpha: .12), borderRadius: BorderRadius.circular(size * .32)),
      child: Icon(icon, color: c, size: size * .52),
    );
  }
}

/// رسالة لطيفة عندما تكون القائمة فارغة، مع رسم دوائر تتحرك بهدوء حول الأيقونة.
class EmptyState extends StatefulWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void initState() {
    super.initState();
    // لا نشغّل الحركة المتكررة داخل الاختبارات حتى لا تعلق pumpAndSettle.
    if (!isRunningTests) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_c.value);
                return SizedBox(
                  width: 176,
                  height: 176,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 158 + 10 * t,
                        height: 158 + 10 * t,
                        decoration: BoxDecoration(color: Brand.mintSoft, shape: BoxShape.circle),
                      ),
                      Container(
                        width: 118,
                        height: 118,
                        decoration: BoxDecoration(color: Brand.mint, shape: BoxShape.circle),
                      ),
                      Transform.translate(
                        offset: Offset(0, -4 * t),
                        child: Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            gradient: Brand.headerGradient,
                            shape: BoxShape.circle,
                            boxShadow: Brand.softShadow(2),
                          ),
                          child: Icon(widget.icon, size: 38, color: Colors.white),
                        ),
                      ),
                      for (var i = 0; i < 3; i++)
                        Transform.translate(
                          offset: Offset(74 * math.cos(i * 2.1 + t), 74 * math.sin(i * 2.1 + t)),
                          child: Container(
                            width: 10.0 - i * 2,
                            height: 10.0 - i * 2,
                            decoration: BoxDecoration(color: Brand.greenLight, shape: BoxShape.circle),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(widget.title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            if (widget.subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                widget.subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// صحيح داخل اختبارات flutter_test، حيث نوقف الحركات المتكررة.
bool get isRunningTests => WidgetsBinding.instance.runtimeType.toString().contains('TestWidgetsFlutterBinding');

/// حوار تأكيد بسيط (حذف، إعادة ضبط...). يرجع true عند الموافقة.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String? confirmText,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(
        destructive ? Icons.warning_amber_rounded : Icons.help_outline_rounded,
        color: destructive ? Theme.of(ctx).colorScheme.error : Brand.green,
        size: 36,
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: message == null && !destructive
          ? null
          : Column(mainAxisSize: MainAxisSize.min, children: [
              if (message != null) Text(message, textAlign: TextAlign.center),
              if (destructive) ...[
                const SizedBox(height: 10),
                Text(tr('اضغط مطولًا على الزر حتى يمتلئ', 'Press and hold the button until it fills'),
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
              ],
            ]),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('إلغاء', 'Cancel'))),
        if (destructive)
          HoldToConfirmButton(label: confirmText ?? tr('احذف', 'Delete'), onConfirmed: () => Navigator.pop(ctx, true))
        else
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(110, 46)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmText ?? tr('نعم', 'Yes')),
          ),
      ],
    ),
  );
  return result ?? false;
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Brand.greenLight),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
}

/// زر الإعدادات في الترويسة، يفتح صفحة "حول التطبيق".
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key, required this.config});
  final AppConfig config;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const ThemeToggleButton(),
      IconButton(
        tooltip: tr('الإعدادات', 'Settings'),
        icon: const Icon(Icons.settings_outlined),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AboutSettingsPage(config: config))),
      ),
    ],
  );
}

/// زر سريع للتبديل بين الوضع الليلي والفاتح.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: Brand.isDark ? tr('الوضع الفاتح', 'Light mode') : tr('الوضع الليلي', 'Dark mode'),
    icon: Icon(Brand.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
    onPressed: () => CorePrefs.setTheme(Brand.isDark ? 'light' : 'dark'),
  );
}

/// سطر بعنوان وقيمة، للملخصات والفواتير.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.bold = false, this.color});
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = (bold ? t.titleMedium : t.bodyLarge)?.copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: style?.copyWith(fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
          ),
          const SizedBox(width: 12),
          Flexible(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: style?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة صغيرة برقم وعنوان وأيقونة، تصلح لصف من الإحصاءات.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon, size: 38),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: Brand.ink),
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: t.bodySmall?.copyWith(color: Brand.inkSoft)),
          ],
        ),
      ),
    );
  }
}
