// تفاعلات دقيقة مشتركة لكل التطبيقات (معيار بلال، 27 ديسمبر 2026):
// مفتاح يتمطط، حذف بالضغط المطوّل، اختيار ينزلق، قلب يمتلئ كسائل،
// فقاعة منزلق تميل مع السرعة، وزر يتحول إلى شريط تقدم.
// كلها تحترم إعداد «تقليل الحركة» في الهاتف (MediaQuery.disableAnimations).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'brand.dart';
import 'lang.dart';

/// هل طلب المستخدم تقليل الحركة من إعدادات الهاتف؟
bool reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

Duration _d(BuildContext context, int ms) => reduceMotion(context) ? Duration.zero : Duration(milliseconds: ms);

// ───────────────────────── 1. مفتاح يتمطط (Toggle Squash) ─────────────────────────

/// مفتاح تشغيل/إيقاف: المقبض يتمطط أفقيًا وينضغط أثناء الانزلاق ثم يرتد بنابض.
class SquashSwitch extends StatefulWidget {
  const SquashSwitch({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  State<SquashSwitch> createState() => _SquashSwitchState();
}

class _SquashSwitchState extends State<SquashSwitch> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, value: widget.value ? 1 : 0);
  bool _pressed = false;

  @override
  void didUpdateWidget(SquashSwitch old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _c.duration = _d(context, 380);
      widget.value ? _c.forward() : _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _toggle() {
    if (widget.onChanged == null) return;
    HapticFeedback.selectionClick();
    widget.onChanged!(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _toggle())},
        child: Builder(builder: (context) {
          final focused = Focus.of(context).hasFocus;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: enabled
                ? (_) {
                    setState(() => _pressed = false);
                    _toggle();
                  }
                : null,
            child: AnimatedScale(
              scale: _pressed ? .97 : 1,
              duration: const Duration(milliseconds: 120),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) {
                  final raw = _c.value; // تقدّم خطي لحساب التمطط
                  final pos = Curves.easeOutBack.transform(raw.clamp(0, 1)); // موضع بنابض
                  final squash = math.sin(math.pi * raw);
                  final track = Color.lerp(cs.surfaceContainerHighest, cs.primary, raw)!;
                  const w = 54.0, h = 32.0, knob = 24.0, pad = 4.0;
                  final travel = w - knob - pad * 2;
                  var x = pad + travel * pos;
                  if (rtl) x = w - knob - x;
                  return Opacity(
                    opacity: enabled ? 1 : .45,
                    child: Container(
                      width: w,
                      height: h,
                      decoration: BoxDecoration(
                        color: track,
                        borderRadius: BorderRadius.circular(h),
                        border: Border.all(
                          color: focused ? cs.primary : (raw < .5 ? cs.outline : Colors.transparent),
                          width: focused ? 2.5 : 1.5,
                        ),
                      ),
                      child: Stack(children: [
                        Positioned(
                          left: x,
                          top: (h - knob) / 2 - 1.5,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.diagonal3Values(1 + .45 * squash, 1 - .16 * squash, 1),
                            child: Container(
                              width: knob,
                              height: knob,
                              decoration: BoxDecoration(
                                color: raw > .5 ? cs.onPrimary : cs.outline,
                                shape: BoxShape.circle,
                                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  );
                },
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// بديل SwitchListTile بمفتاح يتمطط.
class CoreSwitchTile extends StatelessWidget {
  const CoreSwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
    this.title,
    this.subtitle,
    this.secondary,
    this.contentPadding,
    this.dense,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? title;
  final Widget? subtitle;
  final Widget? secondary;
  final EdgeInsetsGeometry? contentPadding;
  final bool? dense;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ListTile(
        leading: secondary,
        title: title,
        subtitle: subtitle,
        dense: dense,
        contentPadding: contentPadding,
        enabled: onChanged != null,
        onTap: onChanged == null ? null : () {
          HapticFeedback.selectionClick();
          onChanged!(!value);
        },
        trailing: ExcludeSemantics(child: SquashSwitch(value: value, onChanged: onChanged)),
      ),
    );
  }
}

// ───────────────────────── 2. الحذف بالضغط المطوّل (Hold to Confirm) ─────────────────────────

/// زر للأفعال الخطرة: لا يعمل بنقرة. اضغط مطولًا فيمتلئ بالأحمر خلال 1200ms،
/// والإفلات المبكر يُفرغه ويلغي. يعمل بالمسافة أو Enter مضغوطة من لوحة المفاتيح،
/// وبالضغط المطوّل لقارئ الشاشة.
class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({super.key, required this.label, required this.onConfirmed, this.icon = Icons.delete_rounded});

  final String label;
  final VoidCallback onConfirmed;
  final IconData icon;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
    reverseDuration: const Duration(milliseconds: 320),
  )..addStatusListener((s) {
      if (s == AnimationStatus.completed && !_done) {
        _done = true;
        HapticFeedback.heavyImpact();
        widget.onConfirmed();
      }
    });
  bool _done = false;
  bool _holding = false;
  final _focus = FocusNode();

  void _start() {
    if (_done) return;
    HapticFeedback.lightImpact();
    setState(() => _holding = true);
    _c.forward();
  }

  void _stop() {
    if (_done) return;
    setState(() => _holding = false);
    _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _key(FocusNode _, KeyEvent e) {
    final k = e.logicalKey;
    if (k != LogicalKeyboardKey.space && k != LogicalKeyboardKey.enter && k != LogicalKeyboardKey.select) {
      return KeyEventResult.ignored;
    }
    if (e is KeyDownEvent) _start();
    if (e is KeyUpEvent) _stop();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      button: true,
      label: widget.label,
      hint: tr('اضغط مطولًا للتأكيد', 'Press and hold to confirm'),
      onLongPress: () {
        if (_done) return;
        _done = true;
        widget.onConfirmed();
      },
      child: Focus(
        focusNode: _focus,
        onKeyEvent: _key,
        child: Builder(builder: (context) {
          final focused = Focus.of(context).hasFocus;
          return GestureDetector(
            onTapDown: (_) => _start(),
            onTapUp: (_) => _stop(),
            onTapCancel: _stop,
            child: AnimatedScale(
              scale: _holding ? .97 : 1,
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              child: Container(
                constraints: const BoxConstraints(minWidth: 150, minHeight: 48),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: focused ? cs.onSurface : cs.error, width: focused ? 2.5 : 1.5),
                ),
                clipBehavior: Clip.antiAlias,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    final v = Curves.easeInOut.transform(_c.value);
                    return Stack(alignment: Alignment.center, children: [
                      Positioned.fill(child: ColoredBox(color: cs.error.withValues(alpha: .10))),
                      Positioned.fill(
                        child: Align(
                          // يمتلئ من بداية السطر إلى نهايته (من اليمين في العربية)
                          alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
                          child: FractionallySizedBox(widthFactor: v, heightFactor: 1, child: ColoredBox(color: cs.error)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(widget.icon, size: 20, color: Color.lerp(cs.error, cs.onError, v)),
                          const SizedBox(width: 8),
                          Text(
                            widget.label,
                            style: TextStyle(
                              fontFamily: Brand.fontFamily,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Color.lerp(cs.error, cs.onError, v),
                            ),
                          ),
                        ]),
                      ),
                    ]);
                  },
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ───────────────────────── 4. اختيار ينزلق (Tap Pill Glide) ─────────────────────────

/// بديل SegmentedButton: خلفية الخيار النشط تنزلق وتتمطط من القديم إلى الجديد.
/// يقبل نفس المعاملات الأساسية (segments و selected و onSelectionChanged).
class GlideSegmentedButton<T> extends StatefulWidget {
  const GlideSegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    this.onSelectionChanged,
    this.showSelectedIcon = true,
    this.style,
  });

  final List<ButtonSegment<T>> segments;
  final Set<T> selected;
  final ValueChanged<Set<T>>? onSelectionChanged;
  final bool showSelectedIcon; // للتوافق فقط
  final ButtonStyle? style; // للتوافق فقط

  @override
  State<GlideSegmentedButton<T>> createState() => _GlideSegmentedButtonState<T>();
}

class _GlideSegmentedButtonState<T> extends State<GlideSegmentedButton<T>> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, value: 1);
  late int _from = _index;
  late int _to = _index;

  int get _index {
    final i = widget.segments.indexWhere((s) => widget.selected.contains(s.value));
    return i < 0 ? 0 : i;
  }

  @override
  void didUpdateWidget(GlideSegmentedButton<T> old) {
    super.didUpdateWidget(old);
    final i = _index;
    if (i != _to) {
      _from = _to;
      _to = i;
      _c.duration = _d(context, 420);
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = widget.segments.length;
    return LayoutBuilder(builder: (context, box) {
      // بلا حدود (داخل Row مثلًا) نأخذ عرضًا طبيعيًا لكل خيار
      final w = box.maxWidth.isFinite ? box.maxWidth : n * 84.0;
      final segW = w / n;
      return Container(
        width: w,
        height: 46,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Stack(children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final forward = _to >= _from;
              // الحافة الأمامية تسبق والخلفية تلحق، فتتمطط الحبة أثناء الانتقال
              final lead = Curves.easeOutCubic.transform(t);
              final trail = Curves.easeInOutCubic.transform(t);
              final a = _from + (_to - _from) * (forward ? trail : lead);
              final b = _from + (_to - _from) * (forward ? lead : trail);
              final inner = segW - 6 / n;
              final start = math.min(a, b) * inner;
              final width = (math.max(a, b) - math.min(a, b)) * inner + inner;
              return PositionedDirectional(
                start: start,
                top: 0,
                bottom: 0,
                width: width,
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: .25), blurRadius: 8, offset: const Offset(0, 2))],
                  ),
                ),
              );
            },
          ),
          Row(children: [
            for (var i = 0; i < n; i++)
              Expanded(child: _segment(context, widget.segments[i], i == _to)),
          ]),
        ]),
      );
    });
  }

  Widget _segment(BuildContext context, ButtonSegment<T> s, bool active) {
    final cs = Theme.of(context).colorScheme;
    final color = active ? cs.onPrimary : cs.onSurfaceVariant;
    final enabled = widget.onSelectionChanged != null && s.enabled;
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        borderRadius: BorderRadius.circular(11),
        onTap: enabled && !active
            ? () {
                HapticFeedback.selectionClick();
                widget.onSelectionChanged!({s.value});
              }
            : null,
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: _d(context, 220),
            curve: Curves.easeOut,
            style: TextStyle(fontFamily: Brand.fontFamily, fontWeight: active ? FontWeight.w800 : FontWeight.w600, fontSize: 14, color: color),
            child: IconTheme.merge(
              data: IconThemeData(color: color, size: 18),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (s.icon != null) ...[s.icon!, if (s.label != null) const SizedBox(width: 5)],
                    if (s.label != null) s.label!,
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 6. زر يتحول إلى شريط تقدم (Button to Progress) ─────────────────────────

/// زر إرسال: عند [busy] يتحول إلى شريط تقدم داخل شكله، ثم إلى حالة نجاح لثانيتين.
class ProgressButton extends StatefulWidget {
  const ProgressButton({super.key, required this.label, required this.busy, required this.onPressed, this.doneLabel});

  final String label;
  final String? doneLabel;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  State<ProgressButton> createState() => _ProgressButtonState();
}

class _ProgressButtonState extends State<ProgressButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6));
  bool _done = false;

  @override
  void didUpdateWidget(ProgressButton old) {
    super.didUpdateWidget(old);
    if (widget.busy && !old.busy) {
      _done = false;
      // يتقدم ببطء حتى 90% ما دام العمل جاريًا (المدة الحقيقية غير معروفة)
      _c.animateTo(.9, duration: const Duration(seconds: 6), curve: Curves.easeOutCubic);
    } else if (!widget.busy && old.busy) {
      _c.animateTo(1, duration: _d(context, 250), curve: Curves.easeOut).then((_) {
        if (!mounted) return;
        setState(() => _done = true);
        Future.delayed(const Duration(milliseconds: 1600), () {
          if (mounted) setState(() => _done = false);
          _c.value = 0;
        });
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final showBar = widget.busy || (_c.value > 0 && !_done);
    return Semantics(
      button: true,
      label: widget.busy ? tr('جارٍ التنفيذ', 'Working') : (_done ? (widget.doneLabel ?? tr('تم', 'Done')) : widget.label),
      child: AnimatedSwitcher(
        duration: _d(context, 260),
        switchInCurve: Curves.easeOut,
        child: showBar
            ? Container(
                key: const ValueKey('bar'),
                height: 52,
                decoration: BoxDecoration(color: cs.primary.withValues(alpha: .18), borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, _) => Stack(children: [
                    Align(
                      alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
                      child: FractionallySizedBox(widthFactor: _c.value, heightFactor: 1, child: ColoredBox(color: cs.primary)),
                    ),
                    Center(
                      child: Text('${(_c.value * 100).round()}%',
                          style: TextStyle(fontFamily: Brand.fontFamily, fontWeight: FontWeight.w800, color: _c.value > .5 ? cs.onPrimary : cs.primary)),
                    ),
                  ]),
                ),
              )
            : FilledButton.icon(
                key: ValueKey(_done),
                onPressed: _done ? null : widget.onPressed,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                icon: Icon(_done ? Icons.check_circle_rounded : Icons.arrow_forward_rounded),
                label: Text(_done ? (widget.doneLabel ?? tr('تم', 'Done')) : widget.label),
              ),
      ),
    );
  }
}

// ───────────────────────── 9. فقاعة منزلق تميل (Velocity Tilt) ─────────────────────────

/// منزلق بفقاعة قيمة فوق المقبض، تميل حسب سرعة السحب وترجع مستقيمة بنابض.
class TiltSlider extends StatefulWidget {
  const TiltSlider({super.key, required this.value, required this.onChanged, this.min = 0, this.max = 1, required this.label});

  final double value, min, max;
  final ValueChanged<double> onChanged;
  final String Function(double) label;

  @override
  State<TiltSlider> createState() => _TiltSliderState();
}

class _TiltSliderState extends State<TiltSlider> with SingleTickerProviderStateMixin {
  late final AnimationController _spring = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  double _tilt = 0, _releaseTilt = 0;
  bool _dragging = false;
  double? _lastV;
  DateTime? _lastT;

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  void _changed(double v) {
    final now = DateTime.now();
    if (_lastV != null && _lastT != null && !reduceMotion(context)) {
      final dt = now.difference(_lastT!).inMicroseconds / 1e6;
      if (dt > 0) {
        final speed = (v - _lastV!) / (widget.max - widget.min) / dt; // نسبة المسار في الثانية
        _tilt = (speed * .12).clamp(-.45, .45);
      }
    }
    _lastV = v;
    _lastT = now;
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(builder: (context, box) {
      const pad = 24.0; // تقريبًا هامش مسار Slider
      final frac = ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);
      final x = pad + (box.maxWidth - pad * 2) * (rtl ? 1 - frac : frac);
      return SizedBox(
        height: 92,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: x - 34,
            top: 0,
            child: AnimatedBuilder(
              animation: _spring,
              builder: (_, _) {
                final angle = _dragging ? _tilt : _releaseTilt * (1 - Curves.elasticOut.transform(_spring.value));
                return AnimatedOpacity(
                  opacity: _dragging || _spring.isAnimating ? 1 : .85,
                  duration: const Duration(milliseconds: 200),
                  child: Transform.rotate(
                    angle: angle,
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: 68,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(color: cs.primary, borderRadius: BorderRadius.circular(12)),
                      child: Text(widget.label(widget.value),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontFamily: Brand.fontFamily, fontWeight: FontWeight.w800, color: cs.onPrimary)),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Slider(
              value: widget.value,
              min: widget.min,
              max: widget.max,
              onChangeStart: (_) => setState(() {
                _dragging = true;
                _spring.stop();
              }),
              onChanged: _changed,
              onChangeEnd: (_) {
                setState(() {
                  _dragging = false;
                  _releaseTilt = _tilt;
                  _tilt = 0;
                  _lastV = null;
                });
                _spring.duration = _d(context, 450);
                _spring.forward(from: 0);
              },
            ),
          ),
        ]),
      );
    });
  }
}

// ───────────────────────── 10. أيقونة تمتلئ كسائل (Liquid Heart) ─────────────────────────

/// أيقونة مفضلة (قلب أو نجمة) تمتلئ من الأسفل للأعلى كسائل بموجة صغيرة.
class LiquidFillIcon extends StatefulWidget {
  const LiquidFillIcon({
    super.key,
    required this.filled,
    this.icon = Icons.favorite_rounded,
    this.outlineIcon = Icons.favorite_border_rounded,
    this.size = 24,
    this.color,
  });

  final bool filled;
  final IconData icon, outlineIcon;
  final double size;
  final Color? color;

  @override
  State<LiquidFillIcon> createState() => _LiquidFillIconState();
}

class _LiquidFillIconState extends State<LiquidFillIcon> with TickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(vsync: this, value: widget.filled ? 1 : 0);
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didUpdateWidget(LiquidFillIcon old) {
    super.didUpdateWidget(old);
    if (old.filled != widget.filled) {
      if (widget.filled) {
        _fill.duration = _d(context, 450);
        _fill.forward(from: 0);
        if (!reduceMotion(context)) _wave.repeat();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) _wave.stop();
        });
        HapticFeedback.lightImpact();
      } else {
        _fill.duration = _d(context, 220);
        _fill.reverse();
      }
    }
  }

  @override
  void dispose() {
    _fill.dispose();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? const Color(0xFFE03131);
    final s = widget.size;
    return AnimatedBuilder(
      animation: Listenable.merge([_fill, _wave]),
      builder: (_, _) {
        final level = Curves.easeOutCubic.transform(_fill.value);
        final pop = widget.filled ? 1 + .18 * math.sin(math.pi * _fill.value) : 1.0;
        return Transform.scale(
          scale: pop,
          child: SizedBox(
            width: s,
            height: s,
            child: Stack(children: [
              Icon(widget.outlineIcon, size: s, color: level > .98 ? color : null),
              ClipPath(
                clipper: _WaveClip(level: level, phase: _wave.value * 2 * math.pi, amp: level < .98 ? s * .06 : 0),
                child: Icon(widget.icon, size: s, color: color),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _WaveClip extends CustomClipper<Path> {
  _WaveClip({required this.level, required this.phase, required this.amp});
  final double level, phase, amp;

  @override
  Path getClip(Size size) {
    final y0 = size.height * (1 - level);
    final p = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width; x += 1) {
      p.lineTo(x, y0 + math.sin(x / size.width * 2 * math.pi + phase) * amp);
    }
    p
      ..lineTo(size.width, size.height)
      ..close();
    return p;
  }

  @override
  bool shouldReclip(_WaveClip old) => old.level != level || old.phase != phase || old.amp != amp;
}

/// يصغّر أي عنصر قليلًا (0.97) عند الضغط عليه.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => setState(() => _down = true),
        onPointerUp: (_) => setState(() => _down = false),
        onPointerCancel: (_) => setState(() => _down = false),
        child: AnimatedScale(scale: _down ? .97 : 1, duration: const Duration(milliseconds: 120), curve: Curves.easeOut, child: widget.child),
      );
}
