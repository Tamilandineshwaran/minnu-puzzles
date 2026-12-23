import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/ads.dart';
import '../l10n/strings.dart';
import '../logic/models.dart';
import 'art.dart';
import 'common.dart';
import 'play_screen.dart';
import 'scenery.dart';
import 'theme.dart';

const _xs = [.24, .54, .76, .50, .26, .50, .76, .52, .24];
const _gap = 160.0;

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
      backgroundColor: const Color(0xFFBDEBFF),
      bottomNavigationBar: s.ads.banner(AdPlace.journey),
      body: SafeArea(
        child: Column(children: [
          const TopBar(title: Str.journey),
          const SizedBox(height: 4),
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
                        Positioned.fill(
                          child: ExcludeSemantics(
                            child: CustomPaint(
                                painter: VillagePainter([for (var i = 0; i < World.values.length; i++) at(i)], gap: _gap)),
                          ),
                        ),
                        for (var i = 0; i < World.values.length; i++)
                          Positioned(
                            left: at(i).dx - 70,
                            top: at(i).dy - 42,
                            width: 140,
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
              width: 82,
              height: 82,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: kInk, width: 2.5),
                boxShadow: [
                  if (current) BoxShadow(color: kGlow.withValues(alpha: .9), blurRadius: 18, spreadRadius: 8),
                  const BoxShadow(color: kInk, offset: Offset(0, 4)),
                ],
              ),
              child: Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: kInk, width: 2)),
                child: WorldIcon(world, size: 38),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.fromLTRB(10, 2, 10, 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kInk, width: 2.2),
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(s.t(Str.worlds[world]!),
                    textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, height: 1.15)),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const DrawnStar(size: 13),
                  const SizedBox(width: 3),
                  Text('$stars/${3 * kLevels}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF8A5A00))),
                ]),
              ]),
            ),
          ]),
          if (current) const Positioned(top: -46, right: 4, child: MinnuView(size: 58)),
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
                      side: const BorderSide(color: kInk, width: 2.5),
                      backgroundColor: s.unlocked(w, l) ? Colors.white : const Color(0xFFF2E6CC),
                    ),
                    onPressed: s.unlocked(w, l)
                        ? () {
                            Navigator.of(sheet).pop();
                            Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayScreen(world: w, level: l)));
                          }
                        : null,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(s.t(Str.levels[l]), style: const TextStyle(fontWeight: FontWeight.w800)),
                      s.unlocked(w, l)
                          ? StarsText(s.stars(w, l))
                          : Icon(Icons.lock_rounded, size: 18, color: kInk, semanticLabel: s.t(Str.locked)),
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
