import 'dart:math' as math;

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

const _colors = [
  Color(0xFF7048E8), Color(0xFF1C7ED6), Color(0xFF0C8599), Color(0xFF2F9E44),
  Color(0xFFF08C00), Color(0xFFE8590C), Color(0xFFD6336C), Color(0xFFAE3EC9),
];

class WheelPainter extends CustomPainter {
  WheelPainter(this.items, this.rotation);
  final List<String> items;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final n = items.length;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation);
    final seg = math.pi * 2 / n;
    final rect = Rect.fromCircle(center: Offset.zero, radius: r);
    for (var i = 0; i < n; i++) {
      final start = -math.pi / 2 + i * seg;
      var color = _colors[i % _colors.length];
      if (n % _colors.length == 1 && i == n - 1) color = Brand.gold;
      canvas.drawArc(rect, start, seg, true, Paint()..color = color);
      canvas.drawArc(
        rect,
        start,
        seg,
        true,
        Paint()
          ..color = Colors.white.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.save();
      canvas.rotate(start + seg / 2);
      final label = items[i].length > 16 ? '${items[i].substring(0, 15)}…' : items[i];
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: Brand.fontFamily,
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: n > 12 ? 12 : (n > 8 ? 14 : 17),
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: r * .62);
      tp.paint(canvas, Offset(r * .9 - tp.width, -tp.height / 2));
      canvas.restore();
    }
    canvas.restore();
    // حلقة خارجية ونقاط مضيئة
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    for (var i = 0; i < 24; i++) {
      final a = i * math.pi / 12;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * (r - 1), 2.6, Paint()..color = Brand.gold);
    }
  }

  @override
  bool shouldRepaint(covariant WheelPainter old) => old.rotation != rotation || old.items != items;
}

/// المؤشر في أعلى العجلة.
class PointerPainter extends CustomPainter {
  const PointerPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawShadow(p, Colors.black, 3, false);
    canvas.drawPath(p, Paint()..color = Brand.gold);
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
