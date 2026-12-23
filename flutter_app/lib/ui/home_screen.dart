import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/ads.dart';
import '../l10n/strings.dart';
import '../logic/rewards.dart';
import 'art.dart';
import 'common.dart';
import 'parents_screen.dart';
import 'scenery.dart';
import 'play_screen.dart';
import 'sprint_screen.dart';
import 'sticker_screen.dart';
import 'theme.dart';
import 'worlds_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    void open(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));
    return Scaffold(
      bottomNavigationBar: s.ads.banner(AdPlace.home),
      body: PaperBackground(
        child: Stack(children: [
          const Positioned(left: 0, right: 0, top: 0, child: SkyScene(height: 380)),
          SafeArea(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: [
              const TopBar(showBack: false),
              SizedBox(
                height: 236,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 40), child: _GlowingMinnu()),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 84),
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _Bubble(text: s.t(Str.tagline)),
                      ),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              Chunky(
                key: const Key('play'),
                color: kGlow,
                depth: 6,
                radius: 22,
                label: s.t(Str.play),
                padding: const EdgeInsets.symmetric(vertical: 6),
                onTap: () => open(const WorldsScreen()),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.play_arrow_rounded, size: 36, color: kInk),
                  const SizedBox(width: 6),
                  Text(s.t(Str.play), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.3)),
                ]),
              ),
              const SizedBox(height: 14),
              if (s.festival != null) ...[
                Chunky(
                  key: const Key('festival'),
                  color: s.festival == Festival.pongal ? const Color(0xFFFFE08A) : const Color(0xFFFFD4C4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Text(
                    s.festival == Festival.pongal ? '🌾🍯 ${s.t(Str.happyPongal)} 🌞🎋' : '🪔✨ ${s.t(Str.happyDeepavali)} 🎆🪔',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(
                    child: _Tile(
                      key: const Key('daily'),
                      color: const Color(0xFFFFD4C4),
                      subColor: const Color(0xFF5B3A2E),
                      art: const GiftIcon(size: 58),
                      title: s.t(Str.daily),
                      sub: s.dailyDoneToday ? '✓ ${s.t(Str.dailyDone)}' : s.t(Str.dailySub),
                      onTap: () => open(const PlayScreen(world: null, level: 0)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Tile(
                      key: const Key('book'),
                      color: const Color(0xFFE3D6FF),
                      subColor: const Color(0xFF3F2E6B),
                      art: const BookIcon(size: 54),
                      title: s.t(Str.stickers),
                      sub: '${s.stickers.length} / ${kStickers.length}',
                      onTap: () => open(const StickerScreen()),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 10),
              Chunky(
                key: const Key('sprint'),
                color: const Color(0xFFCFE4FF),
                label: s.t(Str.sprint),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onTap: () => open(const SprintScreen()),
                child: Row(children: [
                  const StopwatchIcon(size: 54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.t(Str.sprint), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.1)),
                      Text('${s.t(Str.sprintSub)} · ${s.t(Str.best)} ${s.sprintBest}',
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF23406B))),
                    ]),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 32, color: kInk),
                ]),
              ),
              const SizedBox(height: 10),
              const Panel(padding: EdgeInsets.all(14), child: Column(children: [RankCard(), SizedBox(height: 10), WeekLamps()])),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                TextButton.icon(
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: s.toggleSound,
                  icon: Icon(s.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded),
                  label: Text(s.english ? 'Sound' : 'ஒலி'),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  key: const Key('parents'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: () => open(const ParentsScreen()),
                  icon: const Icon(Icons.lock_rounded),
                  label: Text(s.t(Str.parents)),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// A speech bubble beside Minnu.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kInk, width: 2.5),
          boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 4))],
        ),
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.2)),
      );
}

class _Tile extends StatelessWidget {
  const _Tile(
      {super.key, required this.color, required this.subColor, required this.art, required this.title, required this.sub, required this.onTap});
  final Color color, subColor;
  final Widget art;
  final String title, sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Chunky(
        color: color,
        label: title,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Align(alignment: Alignment.topRight, child: art),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, height: 1.05)),
          Text(sub, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: subColor)),
        ]),
      );
}

/// Big Minnu with a softly pulsing glow (still when reduced motion is on).
class _GlowingMinnu extends StatefulWidget {
  const _GlowingMinnu();
  @override
  State<_GlowingMinnu> createState() => _GlowingMinnuState();
}

class _GlowingMinnuState extends State<_GlowingMinnu> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (still) {
      c.stop();
    } else if (!c.isAnimating) {
      c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, child) => Container(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
            BoxShadow(color: Colors.white.withValues(alpha: .10 + .12 * c.value), blurRadius: 40 + 20 * c.value),
          ]),
          child: child,
        ),
        child: const MinnuView(size: 150),
      );
}
