import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/models.dart';
import 'art.dart';
import 'theme.dart';

// The storybook pieces: chunky outlined cards, paper, the sunny scene on the home
// screen, the village map behind Minnu's journey, and small drawn icons.
// Everything is drawn in code, so the app stays small and fully offline.

Paint _fill(Color c) => Paint()..color = c;
Paint _line([double w = 2.5, Color c = kInk]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _both(Canvas c, Path p, Color fill, [double w = 2.5]) {
  c.drawPath(p, _fill(fill));
  c.drawPath(p, _line(w));
}

/// True when looping decoration should move: not in tests, not when the phone asks for less motion.
bool loopsOn(BuildContext context) => MinnuView.animate && MediaQuery.maybeDisableAnimationsOf(context) != true;

/// A storybook card or button: ink outline, a hard ink shadow below, and a press that sinks it.
class Chunky extends StatefulWidget {
  const Chunky({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.onTap,
    this.radius = 22,
    this.depth = 5,
    this.padding = const EdgeInsets.all(14),
    this.shadow = kInk,
    this.border = kInk,
    this.label,
  });
  final Widget child;
  final Color color, shadow, border;
  final VoidCallback? onTap;
  final double radius, depth;
  final EdgeInsets padding;

  /// Read out by screen readers when the card is a button.
  final String? label;

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final sink = _down ? widget.depth - 1 : 0.0;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      transform: Matrix4.translationValues(0, sink, 0),
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: widget.border, width: 2.5),
        boxShadow: [BoxShadow(color: widget.shadow, offset: Offset(0, widget.depth - sink))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius - 2.5),
        child: Padding(padding: widget.padding, child: widget.child),
      ),
    );
    if (widget.onTap == null) return Padding(padding: EdgeInsets.only(bottom: widget.depth), child: box);
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: Padding(padding: EdgeInsets.only(bottom: widget.depth), child: box),
      ),
    );
  }
}

/// Cream paper with soft dots, behind most screens.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, required this.child, this.glow});
  final Widget child;

  /// A soft coloured glow at the top, for celebrations.
  final Color? glow;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _PaperPainter(glow), child: child);
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.glow);
  final Color? glow;
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, _fill(kPaper));
    if (glow != null) {
      final r = Rect.fromCircle(center: Offset(s.width / 2, s.height * .28), radius: s.width * .8);
      c.drawRect(Offset.zero & s, Paint()..shader = RadialGradient(colors: [glow!, glow!.withValues(alpha: 0)]).createShader(r));
    }
    final dot = _fill(kDots);
    for (var y = 13.0; y < s.height; y += 26) {
      for (var x = 13.0; x < s.width; x += 26) {
        c.drawCircle(Offset(x, y), 1.6, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.glow != glow;
}

// ---------------------------------------------------------------- scenery bits

void drawSun(Canvas c, Offset o, double r, double spin) {
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(spin);
  for (var i = 0; i < 12; i++) {
    final a = i * pi / 6;
    c.drawLine(Offset(cos(a), sin(a)) * (r + 6), Offset(cos(a), sin(a)) * (r + 15), _line(3));
  }
  c.restore();
  c.drawCircle(o, r, _fill(kGlow));
  c.drawCircle(o, r, _line());
  c.drawCircle(o + Offset(-r * .32, -r * .1), r * .09, _fill(kInk));
  c.drawCircle(o + Offset(r * .32, -r * .1), r * .09, _fill(kInk));
  c.drawPath(
      Path()
        ..moveTo(o.dx - r * .28, o.dy + r * .25)
        ..quadraticBezierTo(o.dx, o.dy + r * .5, o.dx + r * .28, o.dy + r * .25),
      _line(2.4));
  c.drawOval(Rect.fromCenter(center: o + Offset(-r * .55, r * .2), width: r * .28, height: r * .17), _fill(const Color(0xFFFF8A80)));
  c.drawOval(Rect.fromCenter(center: o + Offset(r * .55, r * .2), width: r * .28, height: r * .17), _fill(const Color(0xFFFF8A80)));
}

void drawCloud(Canvas c, Offset o, double s) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  _both(
      c,
      Path()
        ..moveTo(10, 30)
        ..cubicTo(0, 30, 0, 16, 12, 16)
        ..cubicTo(14, 4, 32, 2, 36, 12)
        ..cubicTo(42, 4, 58, 8, 56, 20)
        ..cubicTo(66, 20, 66, 30, 56, 30)
        ..close(),
      Colors.white,
      2.5 / s);
  c.restore();
}

void drawPalm(Canvas c, Offset o, double s) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  final trunk = Path()
    ..moveTo(18, 80)
    ..cubicTo(20, 60, 22, 40, 28, 22);
  c.drawPath(trunk, _line(9));
  c.drawPath(trunk, _line(5, const Color(0xFFC98A4B)));
  final leaves = Path()
    ..moveTo(28, 22)
    ..cubicTo(14, 10, 2, 14, -4, 26)
    ..cubicTo(8, 18, 18, 20, 28, 22)
    ..moveTo(28, 22)
    ..cubicTo(40, 8, 54, 12, 60, 24)
    ..cubicTo(48, 18, 38, 20, 28, 22)
    ..moveTo(28, 22)
    ..cubicTo(24, 6, 32, -4, 44, -4)
    ..cubicTo(34, 4, 30, 12, 28, 22)
    ..moveTo(28, 22)
    ..cubicTo(20, 6, 8, 2, 0, 8)
    ..cubicTo(12, 8, 22, 14, 28, 22);
  _both(c, leaves, const Color(0xFF3DBB6B), 2.2);
  for (final x in [25.0, 32.0]) {
    c.drawCircle(Offset(x, 25), 4, _fill(const Color(0xFF8B5A2B)));
    c.drawCircle(Offset(x, 25), 4, _line(1.8));
  }
  c.restore();
}

void drawFlower(Canvas c, Offset o, Color col, [double s = 1]) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  c.drawLine(Offset.zero, const Offset(0, 16), _line());
  for (final p in const [Offset(0, -6), Offset(6, 0), Offset(-6, 0), Offset(0, 5)]) {
    c.drawCircle(p, 5, _fill(col));
    c.drawCircle(p, 5, _line(2));
  }
  c.drawCircle(Offset.zero, 3.6, _fill(kGlow));
  c.drawCircle(Offset.zero, 3.6, _line(1.8));
  c.restore();
}

void drawButterfly(Canvas c, Offset o, Color col, double flap) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(1, flap);
  _both(
      c,
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-14, -16, -18, 2, 0, 2)
        ..cubicTo(18, 2, 14, -16, 0, 0)
        ..close(),
      col,
      2);
  c.restore();
  c.drawLine(o, o + const Offset(0, 6), _line(2.2));
}

void drawGopuram(Canvas c, Offset o, [double s = 1]) {
  c.save();
  c.translate(o.dx, o.dy);
  c.scale(s);
  final tiers = Path()
    ..moveTo(10, 80)
    ..lineTo(14, 50)
    ..lineTo(54, 50)
    ..lineTo(58, 80)
    ..close()
    ..moveTo(16, 50)
    ..lineTo(20, 26)
    ..lineTo(48, 26)
    ..lineTo(52, 50)
    ..close()
    ..moveTo(22, 26)
    ..lineTo(26, 8)
    ..lineTo(42, 8)
    ..lineTo(46, 26)
    ..close();
  _both(c, tiers, const Color(0xFFFF9A6A), 2.2);
  _both(
      c,
      Path()
        ..moveTo(28, 8)
        ..lineTo(34, -2)
        ..lineTo(40, 8)
        ..close(),
      kGlow,
      2);
  c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28, 62, 12, 18), const Radius.circular(6)), _fill(kInk));
  c.restore();
}

void drawPond(Canvas c, Offset o) {
  final r = Rect.fromCenter(center: o, width: 68, height: 28);
  c.drawOval(r, _fill(const Color(0xFF5AC8F0)));
  c.drawOval(r, _line(2.2));
  final lotus = Path()
    ..moveTo(o.dx, o.dy - 8)
    ..cubicTo(o.dx - 6, o.dy - 2, o.dx - 6, o.dy + 2, o.dx, o.dy + 4)
    ..cubicTo(o.dx + 6, o.dy + 2, o.dx + 6, o.dy - 2, o.dx, o.dy - 8)
    ..close();
  _both(c, lotus, const Color(0xFFFF8AC2), 1.6);
}

/// A drawn five-point star with an ink outline.
Path starPath(Offset o, double r) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final a = -pi / 2 + i * pi / 5, rr = i.isEven ? r : r * .45;
    final pt = o + Offset(cos(a), sin(a)) * rr;
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

class DrawnStar extends StatelessWidget {
  const DrawnStar({super.key, this.size = 24, this.on = true});
  final double size;
  final bool on;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _StarPainter(on));
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.on);
  final bool on;
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2;
    final p = starPath(Offset(r, r * 1.06), r * .96);
    _both(c, p, on ? kGlow : const Color(0xFFEFE3C8), max(1.4, s.width / 18));
    if (on && s.width > 30) c.drawLine(Offset(r * .78, r * .6), Offset(r * 1.02, r * .48), _line(s.width / 14, Colors.white));
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.on != on;
}

/// Three small drawn stars for a level or world score out of 3.
class StarRow extends StatelessWidget {
  const StarRow(this.n, {super.key, this.size = 14});
  final int n;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
        label: '$n / 3',
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++) DrawnStar(size: size, on: i < n),
        ]),
      );
}

// ---------------------------------------------------------------- the sunny sky scene

/// The home screen's picture-book sky: a smiling sun, drifting clouds, hills,
/// palm trees, flowers and butterflies. Moves gently unless motion is off.
class SkyScene extends StatefulWidget {
  const SkyScene({super.key, this.height = 360});
  final double height;
  @override
  State<SkyScene> createState() => _SkySceneState();
}

class _SkySceneState extends State<SkyScene> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 12));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loopsOn(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(size: Size(double.infinity, widget.height), painter: SkyPainter(_c.value)),
          ),
        ),
      );
}

/// The sunny sky picture. [t] runs 0..1 for the gentle motion; [edge] adds the paper edge at the bottom.
class SkyPainter extends CustomPainter {
  SkyPainter(this.t, {this.edge = true});
  final double t;
  final bool edge;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.save();
    c.scale(w / 390, h / 360);
    const sky = Rect.fromLTWH(0, 0, 390, 360);
    c.drawRect(sky, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kSky, Color(0xFFD6F3FF)]).createShader(sky));
    final wave = sin(t * 2 * pi);
    drawSun(c, const Offset(330, 96), 26, t * 2 * pi / 3);
    drawCloud(c, Offset(30 + 14 * wave, 84), 1);
    drawCloud(c, Offset(196 - 12 * wave, 58), .8);
    _both(
        c,
        Path()
          ..moveTo(0, 270)
          ..cubicTo(60, 226, 130, 230, 190, 262)
          ..cubicTo(250, 220, 330, 214, 390, 250)
          ..lineTo(390, 360)
          ..lineTo(0, 360)
          ..close(),
        kLeaf);
    _both(
        c,
        Path()
          ..moveTo(0, 300)
          ..cubicTo(80, 270, 160, 290, 220, 306)
          ..cubicTo(290, 284, 350, 286, 390, 300)
          ..lineTo(390, 360)
          ..lineTo(0, 360)
          ..close(),
        kGrass);
    drawPalm(c, const Offset(318, 206), .95);
    drawPalm(c, const Offset(14, 226), .75);
    drawFlower(c, const Offset(120, 300), kCoral);
    drawFlower(c, const Offset(150, 312), const Color(0xFFFF8AC2), .8);
    drawFlower(c, const Offset(250, 318), kGlow, .9);
    final flap = .7 + .3 * cos(t * 2 * pi * 24).abs();
    drawButterfly(c, Offset(270 + 10 * sin(t * 2 * pi * 2), 160 + 6 * cos(t * 2 * pi * 3)), const Color(0xFFFF8AC2), flap);
    drawButterfly(c, Offset(70 - 8 * sin(t * 2 * pi * 2), 190 + 5 * sin(t * 2 * pi * 3)), const Color(0xFF8F6BF0), flap);
    // the paper edge where the scene meets the page
    if (edge) {
      c.drawPath(
        Path()
          ..moveTo(0, 330)
          ..cubicTo(90, 312, 200, 346, 390, 322)
          ..lineTo(390, 366)
          ..lineTo(0, 366)
          ..close(),
        _fill(kPaper));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(SkyPainter old) => old.t != t || old.edge != edge;
}

// ---------------------------------------------------------------- the village map

/// The land behind Minnu's journey: grass, a river, a temple tower, a lotus pond,
/// palm trees and flowers. [stops] are the path's stops, top to bottom order as drawn.
class VillagePainter extends CustomPainter {
  VillagePainter(this.stops, {required this.gap});
  final List<Offset> stops;
  final double gap;

  @override
  void paint(Canvas c, Size s) {
    final w = s.width;
    c.drawRect(Offset.zero & s, _fill(const Color(0xFFA6E39A)));
    // soft grass patches
    final patch = _fill(const Color(0xFF8FD685));
    for (var y = 120.0, i = 0; y < s.height; y += 210, i++) {
      c.drawOval(Rect.fromCenter(center: Offset(i.isEven ? w * .25 : w * .7, y), width: 90, height: 20), patch);
    }
    // a river across the land, about halfway
    final ry = s.height * .52;
    final river = Path()
      ..moveTo(-10, ry)
      ..cubicTo(w * .2, ry - 30, w * .35, ry - 10, w * .5, ry + 20)
      ..cubicTo(w * .65, ry + 50, w * .85, ry + 30, w + 10, ry + 10);
    c.drawPath(river, _line(34, kInk));
    c.drawPath(river, _line(28, const Color(0xFF5AC8F0)));
    c.drawPath(river, Paint()
      ..color = const Color(0xFF9BE3FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round);

    // decorations between stops, away from the path
    final rnd = Random(7);
    for (var i = 0; i < stops.length; i++) {
      final p = stops[i];
      final left = p.dx > w / 2;
      final x = left ? w * .08 + rnd.nextDouble() * w * .1 : w * .8 + rnd.nextDouble() * w * .06;
      final y = p.dy + gap * .1;
      switch (i % 5) {
        case 0:
          drawPalm(c, Offset(x - 10, y - 40), .8);
        case 1:
          drawGopuram(c, Offset(x - 26, y - 40), .8);
        case 2:
          drawPond(c, Offset(x + 6, y + 10));
        case 3:
          drawFlower(c, Offset(x, y), kCoral);
          drawFlower(c, Offset(x + 22, y + 12), const Color(0xFFFF8AC2), .8);
        case 4:
          drawPalm(c, Offset(x - 10, y - 40), .7);
          drawFlower(c, Offset(x + 34, y + 30), kGlow, .8);
      }
    }

    // the sandy path joining the stops
    if (stops.isEmpty) return;
    final path = Path()..moveTo(stops.first.dx, stops.first.dy - gap * .6);
    path.lineTo(stops.first.dx, stops.first.dy);
    for (var i = 1; i < stops.length; i++) {
      final a = stops[i - 1], b = stops[i];
      path.cubicTo(a.dx, a.dy + gap / 2, b.dx, b.dy - gap / 2, b.dx, b.dy);
    }
    path.lineTo(stops.last.dx, stops.last.dy + gap * .6);
    c.drawPath(path, _line(30));
    c.drawPath(path, _line(24, kSand));
    final dots = _fill(Colors.white);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 14) {
        c.drawCircle(m.getTangentForOffset(d)!.position, 1.6, dots);
      }
    }
  }

  @override
  bool shouldRepaint(VillagePainter old) => old.stops != stops;
}

// ---------------------------------------------------------------- world icons

/// A small drawn picture for each puzzle world, in its own colour.
class WorldIcon extends StatelessWidget {
  const WorldIcon(this.world, {super.key, this.size = 40});
  final World? world;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _WorldIconPainter(world));
}

class _WorldIconPainter extends CustomPainter {
  _WorldIconPainter(this.w);
  final World? w;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 40);
    final col = worldColor(w);
    Paint fc(Color x) => _fill(x);
    final ln = _line(2);
    switch (w) {
      case World.pattern:
        final t = Path()
          ..moveTo(11, 6)
          ..lineTo(19, 19)
          ..lineTo(3, 19)
          ..close();
        _both(c, t, col, 2);
        c.drawCircle(const Offset(29, 12), 7, fc(kGlow));
        c.drawCircle(const Offset(29, 12), 7, ln);
        final r = RRect.fromRectAndRadius(const Rect.fromLTWH(13, 23, 14, 13), const Radius.circular(2));
        c.drawRRect(r, fc(const Color(0xFF4F8DFF)));
        c.drawRRect(r, ln);
      case World.number:
        final tp = TextPainter(
            text: TextSpan(text: '123', style: TextStyle(fontFamily: kFont, fontSize: 19, fontWeight: FontWeight.w800, color: col)),
            textDirection: TextDirection.ltr)
          ..layout();
        tp.paint(c, Offset(20 - tp.width / 2, 20 - tp.height / 2));
      case World.odd:
        for (final (x, k) in const [(7.0, false), (20.0, false), (33.0, true)]) {
          c.drawCircle(Offset(x, 20), 6.5, fc(k ? col : kGlow));
          c.drawCircle(Offset(x, 20), 6.5, ln);
        }
      case World.size:
        for (final r in const [Rect.fromLTWH(4, 24, 8, 9), Rect.fromLTWH(15, 16, 9, 17), Rect.fromLTWH(27, 7, 10, 26)]) {
          final rr = RRect.fromRectAndRadius(r, const Radius.circular(2));
          c.drawRRect(rr, fc(col));
          c.drawRRect(rr, ln);
        }
      case World.maze:
        c.drawPath(
            Path()
              ..moveTo(5, 7)
              ..lineTo(35, 7)
              ..lineTo(35, 33)
              ..lineTo(5, 33)
              ..lineTo(5, 15)
              ..moveTo(13, 15)
              ..lineTo(27, 15)
              ..lineTo(27, 25)
              ..lineTo(13, 25),
            _line(3, col));
        c.drawCircle(const Offset(20, 20), 2.8, fc(const Color(0xFFFFB300)));
      case World.grid:
        const cols = [Color(0xFFE0457B), kGlow, Color(0xFF4F8DFF), kLeaf];
        for (var i = 0; i < 4; i++) {
          final r = RRect.fromRectAndRadius(Rect.fromLTWH(6 + 15.0 * (i % 2), 6 + 15.0 * (i ~/ 2), 13, 13), const Radius.circular(3));
          c.drawRRect(r, fc(cols[i]));
          c.drawRRect(r, ln);
        }
      case World.turn:
        final arc = Rect.fromCircle(center: const Offset(20, 20), radius: 12);
        c.drawArc(arc, -pi * .2, pi * 1.6, false, _line(4, col));
        _both(
            c,
            Path()
              ..moveTo(31, 6)
              ..lineTo(33, 17)
              ..lineTo(23, 14)
              ..close(),
            col,
            1.6);
      case World.count:
        for (final o in const [Offset(11, 24), Offset(25, 25), Offset(18, 13)]) {
          c.drawCircle(o, 7, fc(col));
          c.drawCircle(o, 7, ln);
          c.drawLine(o + const Offset(0, -7), o + const Offset(2, -10), _line(2, const Color(0xFF3DBB6B)));
        }
      case World.balance:
        c.drawLine(const Offset(20, 9), const Offset(20, 33), _line(3));
        c.drawLine(const Offset(6, 13), const Offset(34, 11), _line(3, col));
        _both(c, Path()..addArc(Rect.fromCircle(center: const Offset(8, 22), radius: 6), 0, pi), kGlow, 2);
        _both(c, Path()..addArc(Rect.fromCircle(center: const Offset(32, 20), radius: 6), 0, pi), kGlow, 2);
        c.drawLine(const Offset(13, 34), const Offset(27, 34), _line(3));
      case World.kolam:
        for (var y = 0; y < 3; y++) {
          for (var x = 0; x < 3; x++) {
            c.drawCircle(Offset(9 + 11.0 * x, 9 + 11.0 * y), 2.2, fc(col));
          }
        }
        c.drawPath(
            Path()
              ..addOval(Rect.fromCircle(center: const Offset(20, 20), radius: 13))
              ..addOval(Rect.fromCircle(center: const Offset(20, 20), radius: 6)),
            _line(2.2));
      case null:
        // today's mix: a gift box
        GiftIcon.paintGift(c, const Size(40, 40));
    }
  }

  @override
  bool shouldRepaint(_WorldIconPainter old) => old.w != w;
}

// ---------------------------------------------------------------- menu icons

/// A wrapped present with a bow and two sparkles.
class GiftIcon extends StatelessWidget {
  const GiftIcon({super.key, this.size = 56});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _FnPainter(paintGift));

  static void paintGift(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 64);
    c.drawPath(starPath(const Offset(9, 10), 6), _fill(kGlow));
    c.drawPath(starPath(const Offset(9, 10), 6), _line(1.5));
    final box = RRect.fromRectAndRadius(const Rect.fromLTWH(14, 26, 38, 30), const Radius.circular(4));
    c.drawRRect(box, _fill(kCoral));
    c.drawRRect(box, _line(2.4));
    final lid = RRect.fromRectAndRadius(const Rect.fromLTWH(10, 18, 46, 10), const Radius.circular(3));
    c.drawRRect(lid, _fill(const Color(0xFFFF9A7A)));
    c.drawRRect(lid, _line(2.4));
    c.drawRect(const Rect.fromLTWH(29, 18, 8, 38), _fill(kGlow));
    c.drawRect(const Rect.fromLTWH(29, 18, 8, 38), _line(2));
    _both(
        c,
        Path()
          ..moveTo(33, 18)
          ..cubicTo(24, 5, 16, 9, 20, 15)
          ..close()
          ..moveTo(33, 18)
          ..cubicTo(42, 5, 50, 9, 46, 15)
          ..close(),
        kGlow,
        2);
    c.restore();
  }
}

/// An open sticker book with a star, a flower and a hill.
class BookIcon extends StatelessWidget {
  const BookIcon({super.key, this.size = 56});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size * 74 / 58, size), painter: _FnPainter(_paint));

  static void _paint(Canvas c, Size s) {
    c.save();
    c.scale(s.height / 58);
    final l = Path()
      ..moveTo(37, 14)
      ..cubicTo(28, 8, 14, 8, 4, 12)
      ..lineTo(4, 52)
      ..cubicTo(14, 48, 28, 48, 37, 54)
      ..close();
    final r = Path()
      ..moveTo(37, 14)
      ..cubicTo(46, 8, 60, 8, 70, 12)
      ..lineTo(70, 52)
      ..cubicTo(60, 48, 46, 48, 37, 54)
      ..close();
    _both(c, l, Colors.white, 2.4);
    _both(c, r, Colors.white, 2.4);
    _both(c, starPath(const Offset(20, 30), 9), kGlow, 1.8);
    c.drawCircle(const Offset(54, 26), 7, _fill(const Color(0xFFFF8AC2)));
    c.drawCircle(const Offset(54, 26), 7, _line(1.8));
    _both(
        c,
        Path()
          ..moveTo(47, 42)
          ..cubicTo(51, 36, 57, 36, 61, 42)
          ..close(),
        const Color(0xFF3DBB6B),
        1.8);
    c.restore();
  }
}

/// A stopwatch with a lightning bolt, for Brain Sprint.
class StopwatchIcon extends StatelessWidget {
  const StopwatchIcon({super.key, this.size = 56});
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size * 56 / 58, size), painter: _FnPainter(_paint));

  static void _paint(Canvas c, Size s) {
    c.save();
    c.scale(s.height / 58);
    final cap = RRect.fromRectAndRadius(const Rect.fromLTWH(22, 2, 12, 7), const Radius.circular(2));
    c.drawRRect(cap, _fill(kCoral));
    c.drawRRect(cap, _line(2));
    c.drawCircle(const Offset(28, 33), 22, _fill(Colors.white));
    c.drawCircle(const Offset(28, 33), 22, _line(2.6));
    _both(
        c,
        Path()
          ..moveTo(31, 18)
          ..lineTo(21, 35)
          ..lineTo(28, 35)
          ..lineTo(25, 47)
          ..lineTo(36, 30)
          ..lineTo(29, 30)
          ..close(),
        kGlow,
        1.6);
    c.restore();
  }
}

/// A honey jar that fills as Minnu's rank grows.
class HoneyJar extends StatelessWidget {
  const HoneyJar({super.key, required this.fill, this.size = 52});
  final double fill;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
        label: '${(fill * 100).round()}%',
        child: CustomPaint(size: Size(size * 46 / 54, size), painter: _JarPainter(fill.clamp(0, 1))),
      );
}

class _JarPainter extends CustomPainter {
  _JarPainter(this.fill);
  final double fill;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.height / 54);
    final jar = Path()
      ..moveTo(6, 16)
      ..lineTo(40, 16)
      ..lineTo(40, 46)
      ..quadraticBezierTo(40, 52, 33, 52)
      ..lineTo(13, 52)
      ..quadraticBezierTo(6, 52, 6, 46)
      ..close();
    c.drawPath(jar, _fill(kPaper));
    c.save();
    c.clipPath(jar);
    final top = 52 - 36 * fill;
    c.drawRect(Rect.fromLTRB(0, top, 46, 54), _fill(const Color(0xFFFFB300)));
    c.restore();
    c.drawPath(jar, _line(2.4));
    final lid = RRect.fromRectAndRadius(const Rect.fromLTWH(4, 6, 38, 10), const Radius.circular(3));
    c.drawRRect(lid, _fill(kCoral));
    c.drawRRect(lid, _line(2.4));
    if (fill > .3) c.drawLine(Offset(16, top + 6), Offset(26, top + 6), _line(3, const Color(0xB3FFFFFF)));
  }

  @override
  bool shouldRepaint(_JarPainter old) => old.fill != fill;
}

/// A little clay lamp, lit or not, for the days-played row.
class Diya extends StatelessWidget {
  const Diya({super.key, required this.lit, this.size = 26});
  final bool lit;
  final double size;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size * 24 / 26), painter: _DiyaPainter(lit));
}

class _DiyaPainter extends CustomPainter {
  _DiyaPainter(this.lit);
  final bool lit;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 26);
    final bowl = Path()
      ..moveTo(2, 12)
      ..lineTo(24, 12)
      ..cubicTo(23, 19, 19, 22, 13, 22)
      ..cubicTo(7, 22, 3, 19, 2, 12)
      ..close();
    if (!lit) {
      c.drawPath(bowl, _fill(const Color(0xFFF2E6CC)));
      c.drawPath(bowl, _line(1.8, const Color(0xFFC9B48A)));
      return;
    }
    _both(
        c,
        Path()
          ..moveTo(13, 2)
          ..cubicTo(16, 6, 16, 9, 13, 11)
          ..cubicTo(10, 9, 10, 6, 13, 2)
          ..close(),
        const Color(0xFFFFB300),
        1.6);
    _both(c, bowl, const Color(0xFFE0703A), 1.8);
  }

  @override
  bool shouldRepaint(_DiyaPainter old) => old.lit != lit;
}

/// Honeycomb cells across the top of a round: filled ones are puzzles done.
class HoneyProgress extends StatelessWidget {
  const HoneyProgress({super.key, required this.done, required this.total});
  final int done, total;
  @override
  Widget build(BuildContext context) => Semantics(
        label: '$done / $total',
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < total; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: i < done ? 1 : 0),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutBack,
                builder: (_, v, __) => CustomPaint(size: const Size(32, 36), painter: _HexPainter(v)),
              ),
            ),
        ]),
      );
}

class _HexPainter extends CustomPainter {
  _HexPainter(this.v);
  final double v;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 40, s.height / 44);
    final hex = Path()
      ..moveTo(20, 2)
      ..lineTo(37, 12)
      ..lineTo(37, 32)
      ..lineTo(20, 42)
      ..lineTo(3, 32)
      ..lineTo(3, 12)
      ..close();
    c.drawPath(hex, _fill(Colors.white));
    if (v > 0) {
      c.save();
      c.translate(20, 22);
      c.scale(v.clamp(0, 1.2));
      c.translate(-20, -22);
      c.drawPath(hex, _fill(const Color(0xFFFFB300)));
      c.drawLine(const Offset(12, 14), const Offset(20, 10), _line(3, const Color(0xB3FFFFFF)));
      c.restore();
    }
    c.drawPath(hex, _line(2.5));
  }

  @override
  bool shouldRepaint(_HexPainter old) => old.v != v;
}

/// Sun rays that turn slowly behind a cheering Minnu.
class SunBurst extends StatefulWidget {
  const SunBurst({super.key, required this.size, required this.on});
  final double size;
  final bool on;
  @override
  State<SunBurst> createState() => _SunBurstState();
}

class _SunBurstState extends State<SunBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 8));

  void _sync() {
    if (widget.on && loopsOn(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SunBurst old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedOpacity(
          opacity: widget.on ? 1 : 0,
          duration: const Duration(milliseconds: 250),
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, __) => CustomPaint(size: Size.square(widget.size), painter: _BurstPainter(_c.value)),
          ),
        ),
      );
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final o = s.center(Offset.zero), r = s.width / 2;
    final p = Paint()
      ..color = kGlow.withValues(alpha: .7)
      ..strokeWidth = s.width / 18
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6 + t * 2 * pi;
      c.drawLine(o + Offset(cos(a), sin(a)) * r * .5, o + Offset(cos(a), sin(a)) * r * .92, p);
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// A red ribbon banner with words on it, for the end of a round.
class Ribbon extends StatelessWidget {
  const Ribbon({super.key, required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 66,
        child: CustomPaint(
          painter: _FnPainter((c, s) {
            final w = s.width;
            _both(
                c,
                Path()
                  ..moveTo(0, 18)
                  ..lineTo(44, 18)
                  ..lineTo(44, 56)
                  ..lineTo(0, 56)
                  ..lineTo(12, 37)
                  ..close()
                  ..moveTo(w, 18)
                  ..lineTo(w - 44, 18)
                  ..lineTo(w - 44, 56)
                  ..lineTo(w, 56)
                  ..lineTo(w - 12, 37)
                  ..close(),
                const Color(0xFFE0573A));
            _both(c, Path()..addRect(Rect.fromLTRB(28, 8, w - 28, 48)), kCoral);
          }),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(40, 6, 40, 18),
            child: Center(
              child: FittedBox(
                child: Text(text,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white, shadows: [Shadow(color: kInk, offset: Offset(0, 2))])),
              ),
            ),
          ),
        ),
      );
}

class _FnPainter extends CustomPainter {
  _FnPainter(this.fn);
  final void Function(Canvas, Size) fn;
  @override
  void paint(Canvas c, Size s) => fn(c, s);
  @override
  bool shouldRepaint(_FnPainter old) => false;
}
