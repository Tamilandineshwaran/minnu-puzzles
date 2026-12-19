import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/ads.dart';
import '../l10n/strings.dart';
import '../logic/models.dart';
import 'art.dart';
import 'common.dart';
import 'play_screen.dart';
import 'theme.dart';

const _icons = {
  World.pattern: '🔺',
  World.number: '🔢',
  World.odd: '🍌',
  World.size: '⭐',
  World.maze: '🪔',
  World.grid: '🧩',
  World.turn: '🔄',
  World.count: '🍎',
  World.balance: '⚖️',
  World.kolam: '🪷',
};
const _deco = ['🌴', '🌺', '🛕', '🪷', '🌾', '🏡', '🥥', '🦚', '🌳'];
const _xs = [.22, .52, .80, .54, .24, .50, .78, .50, .22];
const _gap = 150.0;

/// The next world to play: the first with no stars, else the first not yet full.
World currentWorld(AppState s) {
  int total(World w) => [for (var l = 0; l < kLevels; l++) s.stars(w, l)].fold(0, (a, b) => a + b);
  for (final w in World.values) {
    if (s.stars(w, 0) == 0) return w;
  }
  for (final w in World.values) {
    if (total(w) < 3 * kLevels) return w;
  }
  return World.values.first;
}

/// Minnu's journey: a winding path with one stop for each world.
class WorldsScreen extends StatefulWidget {
  const WorldsScreen({super.key});
  @override
  State<WorldsScreen> createState() => _WorldsScreenState();
}

class _WorldsScreenState extends State<WorldsScreen> {
  final _scroll = ScrollController();
  bool _scrolled = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cur = currentWorld(s);
    final height = 80 + _gap * World.values.length;
    if (!_scrolled) {
      _scrolled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        final y = 70 + World.values.indexOf(cur) * _gap - _scroll.position.viewportDimension / 2;
        _scroll.jumpTo(y.clamp(0, _scroll.position.maxScrollExtent));
      });
    }
    return Scaffold(
      bottomNavigationBar: s.ads.banner(AdPlace.journey),
      body: SafeArea(
        child: Column(children: [
          const TopBar(title: Str.journey),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: LayoutBuilder(builder: (context, box) {
                    final w = box.maxWidth;
                    Offset at(int i) => Offset(_xs[i % _xs.length] * w, 70 + i * _gap);
                    return SizedBox(
                      height: height,
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned.fill(child: CustomPaint(painter: _PathPainter([for (var i = 0; i < World.values.length; i++) at(i)]))),
                        for (var i = 0; i < World.values.length; i++)
                          Positioned(
                            left: (at(i).dx > w / 2 ? at(i).dx - .34 * w : at(i).dx + .30 * w) - 18,
                            top: at(i).dy + 22,
                            child: ExcludeSemantics(child: Text(_deco[i % _deco.length], style: const TextStyle(fontSize: 30))),
                          ),
                        for (var i = 0; i < World.values.length; i++)
                          Positioned(
                            left: at(i).dx - 60,
                            top: at(i).dy - 40,
                            width: 120,
                            child: _Stop(world: World.values[i], current: World.values[i] == cur),
                          ),
                      ]),
                    );
                  }),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.points);
  final List<Offset> points;
  @override
  void paint(Canvas c, Size size) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      path.cubicTo(a.dx, a.dy + _gap / 2, b.dx, b.dy - _gap / 2, b.dx, b.dy);
    }
    c.drawPath(
        path,
        Paint()
          ..color = const Color(0x8CFFE9A8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 14
          ..strokeCap = StrokeCap.round);
    final dots = Paint()..color = Colors.white;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 14) {
        final p = m.getTangentForOffset(d)!.position;
        c.drawCircle(p, 1.6, dots);
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.points != points;
}

class _Stop extends StatelessWidget {
  const _Stop({required this.world, required this.current});
  final World world;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final stars = [for (var l = 0; l < kLevels; l++) s.stars(world, l)].fold(0, (a, b) => a + b);
    final color = worldColor(world);
    return Semantics(
      button: true,
      label: '${s.t(Str.worlds[world]!)}, $stars / ${3 * kLevels}',
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('stop-${world.name}'),
        onTap: () => showLevels(context, world),
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 76,
              height: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 6),
                boxShadow: [
                  if (current) const BoxShadow(color: kGlow, blurRadius: 24, spreadRadius: 6),
                  const BoxShadow(color: Color(0x33000000), offset: Offset(0, 6)),
                ],
              ),
              child: Text(_icons[world]!, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(height: 2),
            Text(s.t(Str.worlds[world]!),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, shadows: [Shadow(blurRadius: 3)])),
            Text('★ $stars/${3 * kLevels}', style: const TextStyle(color: Color(0xFFFFE07A), fontWeight: FontWeight.w700)),
          ]),
          if (current) const Positioned(top: -44, right: -6, child: MinnuView(size: 54)),
        ]),
      ),
    );
  }
}

/// The sheet with the four level buttons for one world.
void showLevels(BuildContext context, World w) {
  final s = AppScope.of(context);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final cs = Theme.of(sheet).colorScheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(s.t(Str.worlds[w]!), textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: worldColor(w))),
            Text(s.t(Str.pickLevel), textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Row(children: [
              for (var l = 0; l < kLevels; l++) ...[
                if (l > 0) const SizedBox(width: 6),
                Expanded(
                  child: OutlinedButton(
                    key: Key('level-${w.name}-$l'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 72),
                      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      side: BorderSide(color: cs.outlineVariant, width: 2),
                      backgroundColor: cs.surfaceContainerHighest,
                    ),
                    onPressed: s.unlocked(w, l)
                        ? () {
                            Navigator.of(sheet).pop();
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayScreen(world: w, level: l)));
                          }
                        : null,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(s.t(Str.levels[l]), style: const TextStyle(fontWeight: FontWeight.w800)),
                      s.unlocked(w, l) ? StarsText(s.stars(w, l)) : Text('🔒', semanticsLabel: s.t(Str.locked)),
                      Text(Str.ages[l], style: const TextStyle(fontSize: 12)),
                    ]),
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 8),
            TextButton(key: const Key('sheet-close'), onPressed: () => Navigator.of(sheet).pop(), child: Text(s.t(Str.close))),
          ]),
        ),
      );
    },
  );
}
