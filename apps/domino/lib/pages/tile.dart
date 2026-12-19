import 'package:flutter/material.dart';

/// رسم حجر دومينو بنقاطه.
class DominoTile extends StatelessWidget {
  const DominoTile({super.key, required this.a, required this.b, this.size = 48, this.selected = false, this.vertical = true});
  final int a;
  final int b;
  final double size;
  final bool selected;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final w = vertical ? size : size * 2;
    final h = vertical ? size * 2 : size;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFC92A2A) : Colors.white,
        borderRadius: BorderRadius.circular(size * .18),
        border: Border.all(color: selected ? const Color(0xFF8B1A1A) : const Color(0xFF2B2B2B), width: 1.6),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: CustomPaint(painter: _TilePainter(a, b, vertical, selected ? Colors.white : const Color(0xFF1C1C1E))),
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.a, this.b, this.vertical, this.color);
  final int a, b;
  final bool vertical;
  final Color color;

  static const _layout = <int, List<(double, double)>>{
    0: [],
    1: [(.5, .5)],
    2: [(.25, .25), (.75, .75)],
    3: [(.25, .25), (.5, .5), (.75, .75)],
    4: [(.25, .25), (.75, .25), (.25, .75), (.75, .75)],
    5: [(.25, .25), (.75, .25), (.5, .5), (.25, .75), (.75, .75)],
    6: [(.25, .22), (.75, .22), (.25, .5), (.75, .5), (.25, .78), (.75, .78)],
  };

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()..color = color;
    final line = Paint()
      ..color = color.withValues(alpha: .5)
      ..strokeWidth = 1.4;
    final half = vertical ? Size(s.width, s.height / 2) : Size(s.width / 2, s.height);
    final unit = vertical ? s.width : s.height;
    if (vertical) {
      canvas.drawLine(Offset(unit * .15, s.height / 2), Offset(s.width - unit * .15, s.height / 2), line);
    } else {
      canvas.drawLine(Offset(s.width / 2, unit * .15), Offset(s.width / 2, s.height - unit * .15), line);
    }
    void dots(int n, Offset o) {
      for (final (x, y) in _layout[n]!) {
        canvas.drawCircle(o + Offset(x * half.width, y * half.height), unit * .085, p);
      }
    }

    dots(a, Offset.zero);
    dots(b, vertical ? Offset(0, s.height / 2) : Offset(s.width / 2, 0));
  }

  @override
  bool shouldRepaint(_TilePainter o) => o.a != a || o.b != b || o.color != color;
}
