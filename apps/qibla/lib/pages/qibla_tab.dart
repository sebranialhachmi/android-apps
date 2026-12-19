import 'dart:async';
import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../compass.dart';
import '../state.dart';

class QiblaTab extends StatefulWidget {
  const QiblaTab({super.key, required this.state});
  final AppState state;

  @override
  State<QiblaTab> createState() => _QiblaTabState();
}

class _QiblaTabState extends State<QiblaTab> {
  Compass? _compass;
  StreamSubscription<double>? _sub;
  Timer? _noSensor;
  double? heading;
  bool unavailable = false;
  bool wasAligned = false;

  @override
  void initState() {
    super.initState();
    if (isRunningTests) return;
    final c = Compass();
    _compass = c;
    _sub = c.headings.listen((h) {
      _noSensor?.cancel();
      final aligned = _diff(h) < 4;
      if (aligned && !wasAligned) HapticFeedback.mediumImpact();
      setState(() {
        heading = h;
        wasAligned = aligned;
      });
    });
    c.start(onError: () => setState(() => unavailable = true));
    _noSensor = Timer(const Duration(seconds: 4), () {
      if (mounted && heading == null) setState(() => unavailable = true);
    });
  }

  double _diff(double h) {
    final d = (widget.state.qibla - h).abs() % 360;
    return d > 180 ? 360 - d : d;
  }

  @override
  void dispose() {
    _noSensor?.cancel();
    _sub?.cancel();
    _compass?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final t = Theme.of(context).textTheme;
    final q = s.qibla;
    final h = heading;
    final aligned = h != null && _diff(h) < 4;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(child: _Fact(label: 'القبلة من الشمال', value: '${q.toStringAsFixed(1)}°')),
                Container(width: 1, height: 36, color: Brand.line),
                Expanded(child: _Fact(label: 'المسافة إلى مكة', value: '${s.kaabaKm.round()} كم')),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(color: aligned ? Brand.green : Brand.mintSoft, borderRadius: BorderRadius.circular(14)),
          child: Text(
            h == null
                ? (unavailable ? 'لم نجد بوصلة في هاتفك. استعمل الزاوية: القبلة ${q.round()}° من الشمال مع عقارب الساعة.' : 'ضع الهاتف مستويًا على يدك…')
                : aligned
                    ? 'أنت باتجاه القبلة'
                    : 'أدر الهاتف حتى يصل السهم إلى الكعبة',
            textAlign: TextAlign.center,
            style: t.titleSmall?.copyWith(color: aligned ? Colors.white : Brand.greenDark, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: -(h ?? 0)),
              duration: const Duration(milliseconds: 200),
              builder: (context, rot, _) => CustomPaint(painter: _Dial(rotation: rot, qibla: q, aligned: aligned, color: Brand.green)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'للدقة: ابتعد عن المعادن والسماعات والمغناطيس، وإن تذبذب السهم حرّك الهاتف في الهواء على شكل رقم 8 لمعايرة البوصلة.',
          textAlign: TextAlign.center,
          style: t.bodySmall,
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(children: [Text(label, style: t.bodySmall), const SizedBox(height: 2), Text(value, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800))]);
  }
}

class _Dial extends CustomPainter {
  _Dial({required this.rotation, required this.qibla, required this.aligned, required this.color});
  final double rotation;
  final double qibla;
  final bool aligned;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = Colors.white);
    canvas.drawCircle(c, r - 2, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = aligned ? color : const Color(0xFFDDE5E8));
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation * math.pi / 180);
    // تدريج
    for (var i = 0; i < 72; i++) {
      final a = i * 5 * math.pi / 180;
      final long = i % 6 == 0;
      final p1 = Offset(math.sin(a), -math.cos(a)) * (r - 10);
      final p2 = Offset(math.sin(a), -math.cos(a)) * (r - (long ? 24 : 16));
      canvas.drawLine(p1, p2, Paint()
        ..strokeWidth = long ? 2.5 : 1.2
        ..color = Colors.black26);
    }
    const labels = {'ش': 0, 'شر': 90, 'ج': 180, 'غ': 270};
    labels.forEach((txt, deg) {
      final a = deg * math.pi / 180;
      final tp = TextPainter(
        text: TextSpan(text: txt, style: TextStyle(fontFamily: 'Tajawal', fontSize: 18, fontWeight: FontWeight.w800, color: deg == 0 ? const Color(0xFFD6336C) : Colors.black54)),
        textDirection: TextDirection.rtl,
      )..layout();
      final pos = Offset(math.sin(a), -math.cos(a)) * (r - 42);
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    });
    // سهم القبلة
    final qa = qibla * math.pi / 180;
    final dir = Offset(math.sin(qa), -math.cos(qa));
    final tip = dir * (r - 58);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, tip, paint);
    // الكعبة عند رأس السهم
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(qa);
    final kaaba = RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -16, 32, 32), const Radius.circular(4));
    canvas.drawRRect(kaaba, Paint()..color = const Color(0xFF1C1C1E));
    canvas.drawRect(const Rect.fromLTWH(-16, -8, 32, 5), Paint()..color = const Color(0xFFFFC857));
    canvas.restore();
    canvas.drawCircle(Offset.zero, 10, Paint()..color = color);
    canvas.restore();
    // مؤشر ثابت أعلى الشاشة = اتجاه الهاتف
    final top = Path()
      ..moveTo(c.dx, 2)
      ..lineTo(c.dx - 10, -14)
      ..lineTo(c.dx + 10, -14)
      ..close();
    canvas.drawPath(top, Paint()..color = aligned ? color : Colors.black54);
  }

  @override
  bool shouldRepaint(covariant _Dial old) => old.rotation != rotation || old.aligned != aligned || old.qibla != qibla;
}
