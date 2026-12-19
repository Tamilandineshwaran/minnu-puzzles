import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// A full-screen confetti layer. Call burst() through a GlobalKey.
/// Turns itself off when the phone asks for reduced motion.
class ConfettiLayer extends StatefulWidget {
  const ConfettiLayer({super.key, required this.child});
  final Widget child;
  @override
  State<ConfettiLayer> createState() => ConfettiLayerState();
}

class _Bit {
  _Bit(this.pos, this.vel, this.color, this.size, this.spin, this.star);
  Offset pos, vel;
  final Color color;
  final double size, spin;
  final bool star;
  double rot = 0, life = 1;
}

const _colors = [
  Color(0xFFFF6B4A), Color(0xFFFFD84D), Color(0xFF2A6FDB), Color(0xFF1F9D55),
  Color(0xFFE0457B), Color(0xFF8E44AD), Color(0xFFF77F00), Color(0xFF5CE1E6),
];

class ConfettiLayerState extends State<ConfettiLayer> with SingleTickerProviderStateMixin {
  final _bits = <_Bit>[];
  final _rand = Random();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  int get activeBits => _bits.length;

  void burst({int count = 40, Offset? at}) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return;
    final size = MediaQuery.sizeOf(context);
    final o = at ?? Offset(size.width / 2, size.height / 3);
    for (var i = 0; i < count; i++) {
      final a = _rand.nextDouble() * 2 * pi, v = 240 + _rand.nextDouble() * 420;
      _bits.add(_Bit(o, Offset(cos(a) * v, sin(a) * v - 300), _colors[i % _colors.length], 4 + _rand.nextDouble() * 5,
          (_rand.nextDouble() - .5) * 12, _rand.nextDouble() < .3));
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    setState(() {});
  }

  void _tick(Duration t) {
    final dt = _last == Duration.zero ? 1 / 60 : (t - _last).inMicroseconds / 1e6;
    _last = t;
    final h = MediaQuery.sizeOf(context).height;
    for (final b in _bits) {
      b.vel = Offset(b.vel.dx * .99, b.vel.dy + 900 * dt);
      b.pos += b.vel * dt;
      b.rot += b.spin * dt;
      b.life -= dt / 1.8;
    }
    _bits.removeWhere((b) => b.life <= 0 || b.pos.dy > h + 20);
    if (_bits.isEmpty) _ticker.stop();
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        widget.child,
        if (_bits.isNotEmpty)
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _ConfettiPainter(List.of(_bits))))),
      ]);
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.bits);
  final List<_Bit> bits;
  @override
  void paint(Canvas c, Size size) {
    for (final b in bits) {
      final paint = Paint()..color = b.color.withValues(alpha: b.life.clamp(0, 1).toDouble());
      c.save();
      c.translate(b.pos.dx, b.pos.dy);
      c.rotate(b.rot);
      if (b.star) {
        final p = Path();
        for (var k = 0; k < 10; k++) {
          final r = k.isOdd ? b.size * .45 : b.size * 1.2, a = pi / 5 * k;
          if (k == 0) {
            p.moveTo(r * cos(a), r * sin(a));
          } else {
            p.lineTo(r * cos(a), r * sin(a));
          }
        }
        c.drawPath(p..close(), paint);
      } else {
        c.drawRect(Rect.fromCenter(center: Offset.zero, width: b.size * 2, height: b.size), paint);
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
