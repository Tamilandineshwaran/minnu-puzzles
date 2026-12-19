import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/data.dart';
import '../logic/models.dart';

Color colorOf(String id) => Color(kColors.firstWhere((c) => c.id == id).argb);

String shapeName(Token t, bool english) {
  final s = kShapes.firstWhere((x) => x.id == t.shape), c = kColors.firstWhere((x) => x.id == t.color);
  return english ? '${c.en} ${s.en}' : '${c.ta} ${s.ta}';
}

/// A coloured shape. scale 1.0 fills the box.
class ShapeView extends StatelessWidget {
  const ShapeView(this.token, {super.key, this.scale = 0.9, this.size = 56, this.english = false});
  final Token token;
  final double scale, size;
  final bool english;

  @override
  Widget build(BuildContext context) => Semantics(
        label: shapeName(token, english),
        child: CustomPaint(size: Size.square(size), painter: _ShapePainter(token, scale)),
      );
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.t, this.scale);
  final Token t;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 100; // draw in a 100x100 box
    canvas.scale(u);
    final fill = Paint()..color = colorOf(t.color);
    final edge = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    final s = scale;
    final path = Path();
    switch (t.shape) {
      case 'circle':
        path.addOval(Rect.fromCircle(center: const Offset(50, 50), radius: 42 * s));
      case 'square':
        path.addRRect(RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(50, 50), width: 84 * s, height: 84 * s), Radius.circular(8 * s)));
      case 'triangle':
        path
          ..moveTo(50, 50 - 42 * s)
          ..lineTo(50 + 44 * s, 50 + 38 * s)
          ..lineTo(50 - 44 * s, 50 + 38 * s)
          ..close();
      case 'diamond':
        path
          ..moveTo(50, 50 - 44 * s)
          ..lineTo(50 + 36 * s, 50)
          ..lineTo(50, 50 + 44 * s)
          ..lineTo(50 - 36 * s, 50)
          ..close();
      case 'heart':
        path
          ..moveTo(50, 52 + 34 * s)
          ..cubicTo(50 - 50 * s, 52 + 2 * s, 50 - 38 * s, 52 - 40 * s, 50, 52 - 18 * s)
          ..cubicTo(50 + 38 * s, 52 - 40 * s, 50 + 50 * s, 52 + 2 * s, 50, 52 + 34 * s)
          ..close();
      default: // star
        for (var i = 0; i < 10; i++) {
          final r = (i.isOdd ? 19 : 44) * s, a = pi / 5 * i - pi / 2;
          final p = Offset(50 + r * cos(a), 52 + r * sin(a));
          if (i == 0) {
            path.moveTo(p.dx, p.dy);
          } else {
            path.lineTo(p.dx, p.dy);
          }
        }
        path.close();
    }
    canvas.drawPath(path, fill);
    canvas.drawPath(path, edge);
  }

  @override
  bool shouldRepaint(_ShapePainter old) => old.t != t || old.scale != scale;
}

/// Minnu the firefly, the game's own original mascot.
/// Minnu bobs, flutters and blinks. Still when the phone asks for less motion.
class MinnuView extends StatefulWidget {
  const MinnuView({super.key, this.size = 64, this.oops = false});
  final double size;
  final bool oops;

  /// Turned off in tests, where a never-ending animation would never settle.
  static bool animate = true;

  @override
  State<MinnuView> createState() => _MinnuViewState();
}

class _MinnuViewState extends State<MinnuView> with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = !MinnuView.animate || MediaQuery.maybeDisableAnimationsOf(context) == true;
    if (still) {
      _c?.dispose();
      _c = null;
    } else {
      _c ??= AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = Size.square(widget.size);
    final c = _c;
    return Semantics(
      label: 'Minnu the firefly',
      child: c == null
          ? CustomPaint(size: size, painter: _MinnuPainter(widget.oops))
          : AnimatedBuilder(
              animation: c,
              builder: (_, __) => CustomPaint(size: size, painter: _MinnuPainter(widget.oops, t: c.value)),
            ),
    );
  }
}

class _MinnuPainter extends CustomPainter {
  _MinnuPainter(this.oops, {this.t});
  final bool oops;
  final double? t; // 0..1 through a 4-second loop, or null when still

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 120);
    final t = this.t;
    final bob = t == null ? 0.0 : sin(t * 2 * pi) * 4; // a slow float up and down
    final flap = t == null ? 1.0 : 0.75 + 0.25 * sin(t * 2 * pi * 8).abs(); // wings every half second
    final blink = t != null && t > 0.94 && t < 0.98; // a quick blink every 4 seconds
    c.translate(0, bob);
    Paint f(int argb) => Paint()..color = Color(argb);
    Paint st(int argb, double w) => Paint()
      ..color = Color(argb)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    c.drawCircle(const Offset(60, 88), 30, f(0x8CFFD84D)); // glow
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(60 + 26 * side, 48);
      c.rotate(side * 25 * pi / 180);
      final wing = Rect.fromCenter(center: Offset.zero, width: 40, height: 26 * flap);
      c.drawOval(wing, f(0xFFD9F4FF));
      c.drawOval(wing, st(0xFF7CC6E6, 2));
      c.restore();
    }
    final body = Rect.fromCenter(center: const Offset(60, 86), width: 40, height: 44);
    c.drawOval(body, f(0xFFFFE680));
    c.drawOval(body, st(0xFFE2A400, 3));
    c.drawLine(const Offset(44, 80), const Offset(76, 80), st(0xFFE2A400, 3));
    c.drawLine(const Offset(43, 90), const Offset(77, 90), st(0xFFE2A400, 3));
    c.drawCircle(const Offset(60, 56), 22, f(0xFFFF8A5C));
    c.drawCircle(const Offset(60, 56), 22, st(0xFFC94A2F, 3));
    final ant = Path()
      ..moveTo(50, 36)
      ..quadraticBezierTo(44, 18, 36, 16)
      ..moveTo(70, 36)
      ..quadraticBezierTo(76, 18, 84, 16);
    c.drawPath(ant, st(0xFF3A2A00, 3));
    c.drawCircle(const Offset(36, 16), 5, f(0xFFFFD84D));
    c.drawCircle(const Offset(84, 16), 5, f(0xFFFFD84D));
    for (final x in [52.0, 68.0]) {
      if (blink) {
        c.drawLine(Offset(x - 5, 54), Offset(x + 5, 54), st(0xFF1D2B2A, 2.5));
        continue;
      }
      c.drawCircle(Offset(x, 53), 6, f(0xFFFFFFFF));
      c.drawCircle(Offset(x + 1, 54), 3.4, f(0xFF1D2B2A));
    }
    c.drawCircle(const Offset(45, 62), 3, f(0x99FF5C8A));
    c.drawCircle(const Offset(75, 62), 3, f(0x99FF5C8A));
    final mouth = Path();
    if (oops) {
      mouth
        ..moveTo(53, 66)
        ..quadraticBezierTo(60, 61, 67, 66);
    } else {
      mouth
        ..moveTo(52, 63)
        ..quadraticBezierTo(60, 72, 68, 63);
    }
    c.drawPath(mouth, st(0xFF3A2A00, 3));
  }

  @override
  bool shouldRepaint(_MinnuPainter old) => old.oops != oops || old.t != t;
}

/// The lamp at the end of a maze.
class LampView extends StatelessWidget {
  const LampView({super.key, this.size = 40});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _LampPainter());
}

class _LampPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    c.drawPath(Path()..moveTo(20, 62)..quadraticBezierTo(50, 92, 80, 62)..close(), Paint()..color = const Color(0xFFC97B1E));
    c.drawPath(Path()..moveTo(50, 18)..quadraticBezierTo(64, 38, 50, 52)..quadraticBezierTo(36, 38, 50, 18), Paint()..color = const Color(0xFFFF9B2F));
    c.drawPath(Path()..moveTo(50, 30)..quadraticBezierTo(56, 40, 50, 48)..quadraticBezierTo(44, 40, 50, 30), Paint()..color = const Color(0xFFFFE680));
    c.drawRect(const Rect.fromLTWH(40, 56, 20, 6), Paint()..color = const Color(0xFF8A4F10));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A 3x3 dot picture for the "Turn it" puzzles.
/// A kolam on a dot grid. With [hideOther], the half to finish is shaded with a "?".
class KolamPicture extends StatelessWidget {
  const KolamPicture({super.key, required this.n, required this.cells, required this.vertical, this.hideOther = false, this.size = 110});
  final int n;
  final List<int> cells;
  final bool vertical, hideOther;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _KolamPainter(n, cells.toSet(), vertical, hideOther));
}

class _KolamPainter extends CustomPainter {
  _KolamPainter(this.n, this.cells, this.vertical, this.hide);
  final int n;
  final Set<int> cells;
  final bool vertical, hide;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 100, 100), const Radius.circular(10)), Paint()..color = const Color(0xFF8B2E1A));
    bool hidden(int i) => hide && (vertical ? i % n >= n ~/ 2 : i ~/ n >= n ~/ 2);
    if (hide) {
      c.drawRect(vertical ? const Rect.fromLTWH(50, 0, 50, 100) : const Rect.fromLTWH(0, 50, 100, 50), Paint()..color = const Color(0x8CC9705A));
      final tp = TextPainter(
        text: const TextSpan(text: '?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, (vertical ? const Offset(75, 50) : const Offset(50, 75)) - Offset(tp.width / 2, tp.height / 2));
    }
    final g = 100 / n;
    for (var i = 0; i < n * n; i++) {
      final x = (i % n) * g + g / 2, y = (i ~/ n) * g + g / 2, r = g * .42;
      if (cells.contains(i) && !hidden(i)) {
        final petal = Path()
          ..moveTo(x, y - r)
          ..quadraticBezierTo(x + r * .9, y - r * .9, x + r, y)
          ..quadraticBezierTo(x + r * .9, y + r * .9, x, y + r)
          ..quadraticBezierTo(x - r * .9, y + r * .9, x - r, y)
          ..quadraticBezierTo(x - r * .9, y - r * .9, x, y - r)
          ..close();
        c.drawPath(petal, Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = g * .09
          ..strokeJoin = StrokeJoin.round);
        c.drawCircle(Offset(x, y), g * .12, Paint()..color = const Color(0xFFFFD84D));
      } else {
        c.drawCircle(Offset(x, y), g * .07, Paint()..color = const Color(0xCCFFFFFF));
      }
    }
    final line = Paint()
      ..color = const Color(0xFFFFD84D)
      ..strokeWidth = 1.6;
    for (var d = 2.0; d < 98; d += 7) {
      c.drawLine(vertical ? Offset(50, d) : Offset(d, 50), vertical ? Offset(50, d + 4) : Offset(d + 4, 50), line);
    }
  }

  @override
  bool shouldRepaint(_KolamPainter old) => old.cells != cells || old.hide != hide || old.vertical != vertical;
}

class TurnPicture extends StatelessWidget {
  const TurnPicture(this.cells, this.color, {super.key, this.size = 72});
  final List<int> cells;
  final String color;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _TurnPainter(cells, colorOf(color), Theme.of(context).colorScheme.onSurface),
      );
}

class _TurnPainter extends CustomPainter {
  _TurnPainter(this.cells, this.color, this.ink);
  final List<int> cells;
  final Color color, ink;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 90);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(1, 1, 88, 88), const Radius.circular(10)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ink.withValues(alpha: .25));
    for (var i = 0; i < 9; i++) {
      final on = cells.contains(i);
      c.drawCircle(Offset(15.0 + (i % 3) * 30, 15.0 + (i ~/ 3) * 30), on ? 11 : 4, Paint()..color = on ? color : ink.withValues(alpha: .2));
    }
  }

  @override
  bool shouldRepaint(_TurnPainter old) => old.cells != cells || old.color != color || old.ink != ink;
}

/// A balance scale: the heavier side hangs lower.
class ScaleView extends StatelessWidget {
  const ScaleView({super.key, required this.left, required this.right, required this.leftHeavy, this.width = 160});
  final Token left, right;
  final bool leftHeavy;
  final double width;
  @override
  Widget build(BuildContext context) {
    final u = width / 200;
    final dy = 16 * u, ly = 40 * u + (leftHeavy ? dy : -dy), ry = 40 * u + (leftHeavy ? -dy : dy);
    final tok = 40 * u;
    return SizedBox(
      width: width,
      height: 130 * u,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: CustomPaint(painter: _ScalePainter(leftHeavy))),
        Positioned(left: 20 * u - tok / 2, top: ly + 34 * u - tok, child: ShapeView(left, size: tok)),
        Positioned(left: 180 * u - tok / 2, top: ry + 34 * u - tok, child: ShapeView(right, size: tok)),
      ]),
    );
  }
}

class _ScalePainter extends CustomPainter {
  _ScalePainter(this.leftHeavy);
  final bool leftHeavy;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 200);
    const wood = Color(0xFF8A5A2B);
    final ly = 40.0 + (leftHeavy ? 16 : -16), ry = 40.0 + (leftHeavy ? -16 : 16);
    c.drawPath(Path()..moveTo(100, 44)..lineTo(86, 122)..lineTo(114, 122)..close(), Paint()..color = wood);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(70, 118, 60, 8), const Radius.circular(4)), Paint()..color = const Color(0xFF6B4220));
    final line = Paint()
      ..color = wood
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    c.drawLine(Offset(20, ly), Offset(180, ry), line);
    c.drawCircle(const Offset(100, 40), 7, Paint()..color = const Color(0xFFFFD84D));
    final thin = Paint()
      ..color = wood
      ..strokeWidth = 2;
    c.drawLine(Offset(20, ly), Offset(20, ly + 34), thin);
    c.drawLine(Offset(180, ry), Offset(180, ry + 34), thin);
    final pan = Paint()..color = const Color(0xFFC98B4B);
    for (final (x, y) in [(20.0, ly + 34), (180.0, ry + 34)]) {
      c.drawPath(Path()..moveTo(x - 24, y)..lineTo(x + 24, y)..quadraticBezierTo(x, y + 14, x - 24, y)..close(), pan);
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) => old.leftHeavy != leftHeavy;
}
