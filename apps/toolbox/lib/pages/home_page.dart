import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../compass.dart';
import '../config.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});
  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _tab = widget.store.getInt('tab');

  @override
  Widget build(BuildContext context) {
    const titles = ['ميزان الماء', 'المسطرة', 'البوصلة', 'الكشاف'];
    return AdScaffold(
      appBar: AppBar(title: Text(titles[_tab]), actions: [SettingsButton(config: appConfig)]),
      body: KeyedSubtree(
        key: ValueKey(_tab),
        child: switch (_tab) {
          0 => const LevelTab(),
          1 => RulerTab(store: widget.store),
          2 => const CompassTab(),
          _ => const TorchTab(),
        },
      ),
      bottomBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          widget.store.setInt('tab', i);
          setState(() => _tab = i);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.align_vertical_center_outlined), selectedIcon: Icon(Icons.align_vertical_center_rounded), label: 'الميزان'),
          NavigationDestination(icon: Icon(Icons.straighten_outlined), selectedIcon: Icon(Icons.straighten_rounded), label: 'المسطرة'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore_rounded), label: 'البوصلة'),
          NavigationDestination(icon: Icon(Icons.flashlight_off_outlined), selectedIcon: Icon(Icons.flashlight_on_rounded), label: 'الكشاف'),
        ],
      ),
    );
  }
}

// ———————————— الميزان ————————————

/// الميلان من حساس التسارع: (ميل يمين/يسار، ميل أمام/خلف) بالدرجات.
(double, double) tiltFrom(double x, double y, double z) {
  final roll = math.atan2(x, math.sqrt(y * y + z * z)) * 180 / math.pi;
  final pitch = math.atan2(y, math.sqrt(x * x + z * z)) * 180 / math.pi;
  return (roll, pitch);
}

class LevelTab extends StatefulWidget {
  const LevelTab({super.key});

  @override
  State<LevelTab> createState() => _LevelTabState();
}

class _LevelTabState extends State<LevelTab> {
  StreamSubscription<AccelerometerEvent>? _sub;
  double _x = 0, _y = 0, _z = 9.8;
  double _offX = 0, _offY = 0;
  bool _none = false;
  bool _wasLevel = false;

  @override
  void initState() {
    super.initState();
    _sub = accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval).listen(
      (e) => setState(() {
        _x += .2 * (e.x - _x);
        _y += .2 * (e.y - _y);
        _z += .2 * (e.z - _z);
      }),
      onError: (_) => setState(() => _none = true),
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (_none) return const EmptyState(icon: Icons.sensors_off_rounded, title: 'لا يوجد حساس', subtitle: 'هاتفك لا يعطي قراءة الميلان.');
    final (r0, p0) = tiltFrom(_x, _y, _z);
    final roll = r0 - _offX, pitch = p0 - _offY;
    final flat = _z.abs() > 7; // الهاتف ممدد على سطح
    final level = flat ? (roll.abs() < .5 && pitch.abs() < .5) : roll.abs() < .5;
    if (level && !_wasLevel) HapticFeedback.lightImpact();
    _wasLevel = level;
    final color = level ? const Color(0xFF2F9E44) : Brand.green;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(flat ? 'الهاتف على سطح: الفقاعة في الوسط يعني مستوٍ' : 'ضع حافة الهاتف على السطح', textAlign: TextAlign.center, style: t.bodyMedium),
        const SizedBox(height: 16),
        Center(
          child: SizedBox.square(
            dimension: 260,
            child: CustomPaint(painter: _BubblePainter(flat ? -roll : -roll, flat ? pitch : 0, color, Brand.inkSoft)),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          flat ? '${roll.abs().toStringAsFixed(1)}° · ${pitch.abs().toStringAsFixed(1)}°' : '${roll.abs().toStringAsFixed(1)}°',
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: t.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: color),
        ),
        Text(level ? 'مستوٍ تمامًا' : 'مائل', textAlign: TextAlign.center, style: t.titleMedium),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => setState(() {
            final (r, p) = tiltFrom(_x, _y, _z);
            _offX = r;
            _offY = p;
          }),
          icon: const Icon(Icons.adjust_rounded),
          label: const Text('اضبط الصفر على وضعه الحالي'),
        ),
        TextButton(onPressed: () => setState(() => _offX = _offY = 0), child: const Text('رجوع للضبط الأصلي')),
      ],
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.dx, this.dy, this.color, this.line);
  final double dx, dy;
  final Color color, line;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = color.withValues(alpha: .10));
    final p = Paint()
      ..color = line.withValues(alpha: .5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(c, r, p);
    canvas.drawCircle(c, r * .22, p);
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), p);
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), p);
    // 10 درجات تملأ نصف القطر.
    var o = Offset(dx, dy) * (r / 10);
    if (o.distance > r * .82) o = o / o.distance * r * .82;
    canvas.drawCircle(c + o, r * .17, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.dx != dx || old.dy != dy || old.color != color;
}

// ———————————— المسطرة ————————————

class RulerTab extends StatefulWidget {
  const RulerTab({super.key, required this.store});
  final LocalStore store;

  @override
  State<RulerTab> createState() => _RulerTabState();
}

class _RulerTabState extends State<RulerTab> {
  // أندرويد يجعل 160 نقطة منطقية ≈ إنش. نسمح بتصحيح ذلك ببطاقة بنكية.
  late double _scale = double.tryParse(widget.store.getString('ruler_scale') ?? '') ?? 1.0;
  late bool _inch = widget.store.getBool('ruler_inch');
  bool _calibrating = false;

  double get _pxPerMm => 160 / 25.4 * _scale;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Row(
            children: [
              GlideSegmentedButton<bool>(
                segments: const [ButtonSegment(value: false, label: Text('سم')), ButtonSegment(value: true, label: Text('إنش'))],
                selected: {_inch},
                showSelectedIcon: false,
                onSelectionChanged: (s) {
                  widget.store.setBool('ruler_inch', s.first);
                  setState(() => _inch = s.first);
                },
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _calibrating = !_calibrating),
                icon: const Icon(Icons.credit_card_rounded),
                label: Text(_calibrating ? 'تم' : 'ضبط'),
              ),
            ],
          ),
        ),
        if (_calibrating)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text('ضع بطاقة بنكية على الشاشة عند الصفر، وحرّك حتى يلمس الخط الأحمر طرفها الآخر (8.56 سم).', style: t.bodySmall),
                TiltSlider(
                  value: _scale,
                  min: .7,
                  max: 1.4,
                  label: (v) => '${(v * 100).round()}%',
                  onChanged: (v) {
                    widget.store.setString('ruler_scale', v.toStringAsFixed(4));
                    setState(() => _scale = v);
                  },
                ),
              ],
            ),
          ),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: CustomPaint(
              painter: _RulerPainter(_pxPerMm, _inch, Brand.ink, _calibrating),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ],
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.pxPerMm, this.inch, this.ink, this.card);
  final double pxPerMm;
  final bool inch;
  final Color ink;
  final bool card;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = ink
      ..strokeWidth = 1.2;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    const top = 8.0;
    if (!inch) {
      final n = ((size.height - top) / pxPerMm).floor();
      for (var mm = 0; mm <= n; mm++) {
        final y = top + mm * pxPerMm;
        final len = mm % 10 == 0 ? 42.0 : (mm % 5 == 0 ? 28.0 : 16.0);
        canvas.drawLine(Offset(0, y), Offset(len, y), p);
        if (mm % 10 == 0) {
          tp.text = TextSpan(text: '${mm ~/ 10}', style: TextStyle(fontFamily: Brand.fontFamily, color: ink, fontSize: 15, fontWeight: FontWeight.w700));
          tp.layout();
          tp.paint(canvas, Offset(48, y - tp.height / 2));
        }
      }
    } else {
      final pxPerSixteenth = pxPerMm * 25.4 / 16;
      final n = ((size.height - top) / pxPerSixteenth).floor();
      for (var s = 0; s <= n; s++) {
        final y = top + s * pxPerSixteenth;
        final len = s % 16 == 0 ? 42.0 : (s % 8 == 0 ? 32.0 : (s % 4 == 0 ? 24.0 : (s % 2 == 0 ? 16.0 : 10.0)));
        canvas.drawLine(Offset(0, y), Offset(len, y), p);
        if (s % 16 == 0) {
          tp.text = TextSpan(text: '${s ~/ 16}', style: TextStyle(fontFamily: Brand.fontFamily, color: ink, fontSize: 15, fontWeight: FontWeight.w700));
          tp.layout();
          tp.paint(canvas, Offset(48, y - tp.height / 2));
        }
      }
    }
    if (card) {
      final y = top + 85.6 * pxPerMm;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), Paint()
        ..color = const Color(0xFFE03131)
        ..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.pxPerMm != pxPerMm || old.inch != inch || old.card != card || old.ink != ink;
}

// ———————————— البوصلة ————————————

const _dirs = ['شمال', 'شمال شرق', 'شرق', 'جنوب شرق', 'جنوب', 'جنوب غرب', 'غرب', 'شمال غرب'];

String directionName(double h) => _dirs[((h + 22.5) % 360 ~/ 45)];

class CompassTab extends StatefulWidget {
  const CompassTab({super.key});

  @override
  State<CompassTab> createState() => _CompassTabState();
}

class _CompassTabState extends State<CompassTab> {
  final _c = Compass();
  StreamSubscription<double>? _sub;
  double? _h;
  bool _none = false;

  @override
  void initState() {
    super.initState();
    _c.start(onError: () => mounted ? setState(() => _none = true) : null);
    _sub = _c.headings.listen((h) => setState(() => _h = h));
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _h == null) setState(() => _none = true);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final h = _h;
    if (h == null && _none) {
      return const EmptyState(icon: Icons.explore_off_rounded, title: 'لا توجد بوصلة', subtitle: 'هاتفك لا يحتوي حساسًا مغناطيسيًا.');
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(h == null ? '--' : '${h.round()}°', textAlign: TextAlign.center, style: t.displayMedium?.copyWith(fontWeight: FontWeight.w800)),
        Text(h == null ? 'جارٍ القراءة…' : directionName(h), textAlign: TextAlign.center, style: t.titleLarge),
        const SizedBox(height: 16),
        Center(
          child: SizedBox.square(
            dimension: 280,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: -(h ?? 0) * math.pi / 180,
                  child: CustomPaint(size: const Size.square(280), painter: _DialPainter(Brand.ink, Brand.surface)),
                ),
                const Positioned(top: 0, child: Icon(Icons.arrow_drop_down_rounded, size: 44, color: Color(0xFFE03131))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'أبعد الهاتف عن المعادن والمغناطيس. إن اضطربت القراءة حرّك الهاتف في الهواء على شكل رقم 8.',
          textAlign: TextAlign.center,
          style: t.bodySmall,
        ),
      ],
    );
  }
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.ink, this.face);
  final Color ink, face;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 10;
    canvas.drawCircle(c, r, Paint()..color = face);
    canvas.drawCircle(c, r, Paint()
      ..color = ink.withValues(alpha: .3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    final p = Paint()..color = ink;
    for (var d = 0; d < 360; d += 5) {
      final a = d * math.pi / 180;
      final len = d % 30 == 0 ? 16.0 : 7.0;
      final o = Offset(math.sin(a), -math.cos(a));
      canvas.drawLine(c + o * r, c + o * (r - len), p..strokeWidth = d % 30 == 0 ? 2.5 : 1);
    }
    const names = {0: 'ش', 90: 'ق', 180: 'ج', 270: 'غ'};
    final tp = TextPainter(textDirection: TextDirection.rtl);
    names.forEach((d, n) {
      final a = d * math.pi / 180;
      tp.text = TextSpan(text: n, style: TextStyle(fontFamily: Brand.fontFamily, color: d == 0 ? const Color(0xFFE03131) : ink, fontSize: 24, fontWeight: FontWeight.w800));
      tp.layout();
      final o = c + Offset(math.sin(a), -math.cos(a)) * (r - 38);
      tp.paint(canvas, o - Offset(tp.width / 2, tp.height / 2));
    });
    // إبرة الشمال.
    final north = Path()
      ..moveTo(c.dx, c.dy - r * .55)
      ..lineTo(c.dx - 12, c.dy)
      ..lineTo(c.dx + 12, c.dy)
      ..close();
    final south = Path()
      ..moveTo(c.dx, c.dy + r * .55)
      ..lineTo(c.dx - 12, c.dy)
      ..lineTo(c.dx + 12, c.dy)
      ..close();
    canvas.drawPath(north, Paint()..color = const Color(0xFFE03131));
    canvas.drawPath(south, Paint()..color = ink.withValues(alpha: .5));
    canvas.drawCircle(c, 6, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.ink != ink || old.face != face;
}

// ———————————— الكشاف ————————————

class TorchTab extends StatefulWidget {
  const TorchTab({super.key});

  @override
  State<TorchTab> createState() => _TorchTabState();
}

class _TorchTabState extends State<TorchTab> {
  static const _ch = MethodChannel('toolbox/torch');
  bool _on = false;
  bool? _available;
  bool _screen = false;

  @override
  void initState() {
    super.initState();
    _ch.invokeMethod<bool>('available').then((v) {
      if (mounted) setState(() => _available = v ?? false);
    }).catchError((_) {
      if (mounted) setState(() => _available = false);
      return null;
    });
  }

  @override
  void dispose() {
    if (_on) _ch.invokeMethod('set', false).catchError((_) => null);
    super.dispose();
  }

  Future<void> _toggle() async {
    HapticFeedback.mediumImpact();
    final want = !_on;
    final ok = await _ch.invokeMethod<bool>('set', want).catchError((_) => false) ?? false;
    if (!mounted) return;
    if (ok) {
      setState(() => _on = want);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر تشغيل الفلاش. جرّب ضوء الشاشة.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (_screen) {
      return GestureDetector(
        onTap: () => setState(() => _screen = false),
        child: Container(
          color: Colors.white,
          alignment: Alignment.bottomCenter,
          padding: const EdgeInsets.all(24),
          child: const Text('اضغط للإغلاق', style: TextStyle(color: Colors.black45)),
        ),
      );
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _available == true ? _toggle : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _on ? const Color(0xFFFFD43B) : Brand.surface,
                boxShadow: _on ? [const BoxShadow(color: Color(0x88FFD43B), blurRadius: 60, spreadRadius: 10)] : null,
                border: Border.all(color: Brand.inkSoft.withValues(alpha: .3), width: 2),
              ),
              child: Icon(_on ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded, size: 84, color: _on ? Colors.black87 : Brand.ink),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            _available == false ? 'هاتفك بلا فلاش' : (_on ? 'الكشاف يعمل' : 'اضغط لتشغيل الكشاف'),
            style: t.titleLarge,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => setState(() => _screen = true),
            icon: const Icon(Icons.light_mode_rounded),
            label: const Text('ضوء الشاشة'),
          ),
        ],
      ),
    );
  }
}
