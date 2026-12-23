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

/// How Minnu feels: resting, cheering a right answer, or gently sorry after a miss.
enum MinnuMood { happy, cheer, oops }

/// Minnu the bee, the game's own original mascot.
/// Minnu floats, flaps and blinks. A cheer is a jump with a big smile and sparkles,
/// then Minnu settles back to a smile; a miss is a small wobble with a sorry face
/// that stays kind. Each time [pulse] changes the reaction plays again.
/// Still when the phone asks for less motion.
class MinnuView extends StatefulWidget {
  const MinnuView({super.key, this.size = 64, this.oops = false, this.mood, this.pulse = 0});
  final double size;
  final bool oops;
  final MinnuMood? mood;
  final int pulse;

  MinnuMood get feel => mood ?? (oops ? MinnuMood.oops : MinnuMood.happy);

  /// Turned off in tests, where a never-ending animation would never settle.
  static bool animate = true;

  @override
  State<MinnuView> createState() => _MinnuViewState();
}

class _MinnuViewState extends State<MinnuView> with TickerProviderStateMixin {
  AnimationController? _loop; // floating, flapping, blinking
  AnimationController? _react; // one cheer jump or sorry wobble
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) == true;
    if (!MinnuView.animate || _still) {
      _loop?.dispose();
      _loop = null;
    } else {
      _loop ??= AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    }
    if (MinnuView.animate && _react == null) {
      _react = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
      if (widget.feel != MinnuMood.happy) _react!.forward();
    }
  }

  @override
  void didUpdateWidget(MinnuView old) {
    super.didUpdateWidget(old);
    if (widget.feel != MinnuMood.happy && (widget.feel != old.feel || widget.pulse != old.pulse)) {
      _react?.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _loop?.dispose();
    _react?.dispose();
    super.dispose();
  }

  _MinnuPainter _painter() {
    final r = _react;
    final reacting = r != null && r.isAnimating;
    var face = widget.feel;
    // The big cheer face lasts as long as the jump, then Minnu smiles again.
    if (face == MinnuMood.cheer && r != null && !reacting) face = MinnuMood.happy;
    return _MinnuPainter(
      face,
      t: _loop?.value,
      r: reacting && !_still ? r.value : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = Size.square(widget.size);
    final listen = <Listenable>[if (_loop != null) _loop!, if (_react != null) _react!];
    return Semantics(
      label: 'Minnu the bee',
      child: listen.isEmpty
          ? CustomPaint(size: size, painter: _painter())
          : AnimatedBuilder(
              animation: Listenable.merge(listen),
              builder: (_, __) => CustomPaint(size: size, painter: _painter()),
            ),
    );
  }
}

/// Straight-line steps between keyframes, eased within each step.
double _keys(double p, List<double> at, List<double> v) {
  for (var i = 1; i < at.length; i++) {
    if (p <= at[i]) {
      final k = Curves.easeInOut.transform(((p - at[i - 1]) / (at[i] - at[i - 1])).clamp(0.0, 1.0));
      return v[i - 1] + (v[i] - v[i - 1]) * k;
    }
  }
  return v.last;
}

class _MinnuPainter extends CustomPainter {
  _MinnuPainter(this.face, {this.t, this.r});
  final MinnuMood face;
  final double? t; // 0..1 through a 4-second loop, or null when still
  final double? r; // 0..1 through a 1.4-second reaction, or null

  static const _ink = Color(0xFF3B2A1A);

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 120);
    final t = this.t, r = this.r;
    Paint f(int argb) => Paint()..color = Color(argb);
    Paint st(Color col, double w) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;

    // a slow float
    if (t != null) c.translate(0, -2 + 2 * cos(t * 2 * pi * 4 / 3));
    // the reaction: a jump for a cheer, a small wobble for a miss
    if (r != null) {
      final p = (r / (900 / 1400)).clamp(0.0, 1.0);
      const pivot = Offset(60, 100);
      c.translate(pivot.dx, pivot.dy);
      if (face == MinnuMood.oops) {
        c.rotate(_keys(p, const [0, .2, .4, .6, .8, 1], const [0, -8, 6, -4, 2, 0]) * pi / 180);
      } else {
        c.translate(0, _keys(p, const [0, .3, .55, .75, 1], const [0, -14, 0, -5, 0]));
        final sx = _keys(p, const [0, .3, .55, .75, 1], const [1, 1.06, .96, 1, 1]);
        final sy = _keys(p, const [0, .3, .55, .75, 1], const [1, 1.06, 1.04, 1, 1]);
        c.scale(sx, sy);
      }
      c.translate(-pivot.dx, -pivot.dy);
    }

    // soft glow behind the tail
    c.drawCircle(
      const Offset(60, 90),
      34,
      Paint()
        ..shader = const RadialGradient(colors: [Color(0xE6FFE680), Color(0x00FFE680)])
            .createShader(Rect.fromCircle(center: const Offset(60, 90), radius: 34)),
    );

    // wings on Minnu's back, beside the body; they flap fast when cheering, slowly when sorry
    final secs = (t ?? 0) * 4 + (r ?? 0) * 1.4;
    final period = face == MinnuMood.cheer && r != null
        ? .24
        : face == MinnuMood.oops
            ? 1.6
            : .9;
    final flap = t == null && r == null ? 1.0 : 1 - .28 * (.5 - .5 * cos(secs / period * 2 * pi));
    final wingFill = f(0xF2FFFFFF), wingLine = st(_ink, 2.2);
    void wing(double side) {
      c.save();
      final ox = 60 - 14 * side;
      c.translate(ox, 82);
      c.scale(1, flap);
      c.translate(-ox, -82);
      for (final w in [
        (Offset(60 - 31 * side, 74), 38.0, 21.0, 22.0),
        (Offset(60 - 27 * side, 92), 24.0, 14.0, -18.0),
      ]) {
        c.save();
        c.translate(w.$1.dx, w.$1.dy);
        c.rotate(w.$4 * side * pi / 180);
        final o = Rect.fromCenter(center: Offset.zero, width: w.$2, height: w.$3);
        c.drawOval(o, wingFill);
        c.drawOval(o, wingLine);
        c.restore();
      }
      c.restore();
    }

    wing(1);
    wing(-1);

    // arms: up for a cheer, down otherwise
    final cheerFace = face == MinnuMood.cheer;
    final arms = Path();
    if (cheerFace) {
      arms
        ..moveTo(41, 78)
        ..quadraticBezierTo(34, 72, 31, 63)
        ..moveTo(79, 78)
        ..quadraticBezierTo(86, 72, 89, 63);
    } else {
      arms
        ..moveTo(40, 80)
        ..quadraticBezierTo(35, 85, 36, 90)
        ..moveTo(80, 80)
        ..quadraticBezierTo(85, 85, 84, 90);
    }
    c.drawPath(arms, st(_ink, 3));

    // striped body and glowing tail
    final body = Rect.fromCenter(center: const Offset(60, 82), width: 44, height: 46);
    c.drawOval(body, f(0xFFFFC83D));
    c.save();
    c.clipPath(Path()..addOval(body));
    c.drawRect(const Rect.fromLTWH(30, 76, 60, 7), Paint()..color = _ink);
    c.drawRect(const Rect.fromLTWH(30, 90, 60, 7), Paint()..color = _ink);
    c.restore();
    c.drawOval(body, st(_ink, 2.6));
    c.drawCircle(const Offset(60, 104), 4.5, f(0xFFFFF6C2));

    // antennae
    final ant = Path()
      ..moveTo(51, 31)
      ..quadraticBezierTo(46, 18, 40, 13)
      ..moveTo(69, 31)
      ..quadraticBezierTo(74, 18, 80, 13);
    c.drawPath(ant, st(_ink, 2.8));
    for (final x in const [40.0, 80.0]) {
      c.drawCircle(Offset(x, 13), 4.5, f(0xFFFF7A59));
      c.drawCircle(Offset(x, 13), 4.5, st(_ink, 2));
    }

    // head
    c.drawCircle(
      const Offset(60, 50),
      24,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFD95A), Color(0xFFF5B82E)],
        ).createShader(Rect.fromCircle(center: const Offset(60, 50), radius: 24)),
    );
    c.drawCircle(const Offset(60, 50), 24, st(_ink, 2.6));
    c.save();
    c.translate(52, 38);
    c.rotate(-20 * pi / 180);
    c.drawOval(Rect.fromCenter(center: Offset.zero, width: 16, height: 8), f(0x59FFFFFF));
    c.restore();

    // face
    if (face == MinnuMood.oops) {
      final brows = Path()
        ..moveTo(45, 41.5)
        ..lineTo(55, 39)
        ..moveTo(75, 41.5)
        ..lineTo(65, 39);
      c.drawPath(brows, st(_ink, 2.4));
    }
    if (cheerFace) {
      final happyEyes = Path()
        ..moveTo(46, 51)
        ..quadraticBezierTo(51, 44, 56, 51)
        ..moveTo(64, 51)
        ..quadraticBezierTo(69, 44, 74, 51);
      c.drawPath(happyEyes, st(_ink, 3.2));
    } else {
      final blink = t != null && t > .94 && t < .98;
      for (final x in [51.0, 69.0]) {
        c.drawOval(
            Rect.fromCenter(center: Offset(x, 50), width: 9.2, height: blink ? 1.4 : 12.4), Paint()..color = _ink);
        if (!blink) c.drawCircle(Offset(x + 1.6, 47.4), 1.7, f(0xFFFFFFFF));
      }
    }
    c.drawOval(Rect.fromCenter(center: const Offset(42.5, 58), width: 8.4, height: 5.4), f(0xBFFF8A80));
    c.drawOval(Rect.fromCenter(center: const Offset(77.5, 58), width: 8.4, height: 5.4), f(0xBFFF8A80));
    switch (face) {
      case MinnuMood.cheer:
        c.drawPath(
          Path()
            ..moveTo(51, 58)
            ..quadraticBezierTo(60, 71, 69, 58)
            ..close(),
          f(0xFF7A2E1E),
        );
        c.drawPath(
          Path()
            ..moveTo(55, 63.5)
            ..quadraticBezierTo(60, 67, 65, 63.5)
            ..quadraticBezierTo(60, 69.5, 55, 63.5)
            ..close(),
          f(0xFFFF7A7A),
        );
      case MinnuMood.oops:
        c.drawPath(
          Path()
            ..moveTo(54, 62)
            ..quadraticBezierTo(57, 60, 60, 62)
            ..quadraticBezierTo(63, 64, 66, 62),
          st(_ink, 2.6),
        );
      case MinnuMood.happy:
        c.drawPath(
          Path()
            ..moveTo(53, 59)
            ..quadraticBezierTo(60, 66, 67, 59),
          st(_ink, 2.8),
        );
    }

    // sparkles around a cheer
    if (cheerFace) {
      final tw = r == null ? 1.0 : .6 + .55 * (.5 - .5 * cos(r * 1.4 / .9 * 2 * pi));
      for (final s in const [(18.0, 30.0, 6.0), (102.0, 26.0, 5.0), (100.0, 84.0, 4.0)]) {
        final x = s.$1, y = s.$2, k = s.$3 * tw;
        c.drawPath(
          Path()
            ..moveTo(x, y - k)
            ..quadraticBezierTo(x, y, x + k, y)
            ..quadraticBezierTo(x, y, x, y + k)
            ..quadraticBezierTo(x, y, x - k, y)
            ..quadraticBezierTo(x, y, x, y - k)
            ..close(),
          f(0xFFFFE066),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MinnuPainter old) => old.face != face || old.t != t || old.r != r;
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
    c.drawPath(
        Path()
          ..moveTo(20, 62)
          ..quadraticBezierTo(50, 92, 80, 62)
          ..close(),
        Paint()..color = const Color(0xFFC97B1E));
    c.drawPath(
        Path()
          ..moveTo(50, 18)
          ..quadraticBezierTo(64, 38, 50, 52)
          ..quadraticBezierTo(36, 38, 50, 18),
        Paint()..color = const Color(0xFFFF9B2F));
    c.drawPath(
        Path()
          ..moveTo(50, 30)
          ..quadraticBezierTo(56, 40, 50, 48)
          ..quadraticBezierTo(44, 40, 50, 30),
        Paint()..color = const Color(0xFFFFE680));
    c.drawRect(const Rect.fromLTWH(40, 56, 20, 6), Paint()..color = const Color(0xFF8A4F10));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A 3x3 dot picture for the "Turn it" puzzles.
/// A kolam on a dot grid. With [hideOther], the half to finish is shaded with a "?".
class KolamPicture extends StatelessWidget {
  const KolamPicture(
      {super.key,
      required this.n,
      required this.cells,
      required this.vertical,
      this.hideOther = false,
      this.size = 110});
  final int n;
  final List<int> cells;
  final bool vertical, hideOther;
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _KolamPainter(n, cells.toSet(), vertical, hideOther));
}

class _KolamPainter extends CustomPainter {
  _KolamPainter(this.n, this.cells, this.vertical, this.hide);
  final int n;
  final Set<int> cells;
  final bool vertical, hide;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 100);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 100, 100), const Radius.circular(10)),
        Paint()..color = const Color(0xFF8B2E1A));
    bool hidden(int i) => hide && (vertical ? i % n >= n ~/ 2 : i ~/ n >= n ~/ 2);
    if (hide) {
      c.drawRect(vertical ? const Rect.fromLTWH(50, 0, 50, 100) : const Rect.fromLTWH(0, 50, 100, 50),
          Paint()..color = const Color(0x8CC9705A));
      final tp = TextPainter(
        text:
            const TextSpan(text: '?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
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
        c.drawPath(
            petal,
            Paint()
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
    c.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(1, 1, 88, 88), const Radius.circular(10)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ink.withValues(alpha: .25));
    for (var i = 0; i < 9; i++) {
      final on = cells.contains(i);
      c.drawCircle(Offset(15.0 + (i % 3) * 30, 15.0 + (i ~/ 3) * 30), on ? 11 : 4,
          Paint()..color = on ? color : ink.withValues(alpha: .2));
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
    c.drawPath(
        Path()
          ..moveTo(100, 44)
          ..lineTo(86, 122)
          ..lineTo(114, 122)
          ..close(),
        Paint()..color = wood);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(70, 118, 60, 8), const Radius.circular(4)),
        Paint()..color = const Color(0xFF6B4220));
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
      c.drawPath(
          Path()
            ..moveTo(x - 24, y)
            ..lineTo(x + 24, y)
            ..quadraticBezierTo(x, y + 14, x - 24, y)
            ..close(),
          pan);
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) => old.leftHeavy != leftHeavy;
}
