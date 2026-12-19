import 'package:flutter/material.dart';

import '../app_state.dart';
import '../services/ads.dart';
import '../l10n/strings.dart';
import '../logic/rewards.dart';
import 'art.dart';
import 'common.dart';
import 'parents_screen.dart';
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
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(14), children: [
          const TopBar(showBack: false),
          const SizedBox(height: 8),
          const Center(child: _GlowingMinnu()),
          Text(s.t(Str.tagline), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 19, height: 1.3)),
          const SizedBox(height: 16),
          Center(
            child: FilledButton(
              key: const Key('play'),
              style: FilledButton.styleFrom(
                  backgroundColor: kGlow, foregroundColor: const Color(0xFF3A2A00), padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 12)),
              onPressed: () => open(const WorldsScreen()),
              child: Text(s.t(Str.play), style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(height: 16),
          if (s.festival != null) ...[
            Container(
              key: const Key('festival'),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                    colors: s.festival == Festival.pongal ? const [Color(0xFFFFCF3F), Color(0xFFFF8A5C)] : const [Color(0xFFFFD84D), Color(0xFFFF6B4A)]),
              ),
              child: Text(
                s.festival == Festival.pongal ? '🌾🍯 ${s.t(Str.happyPongal)} 🌞🎋' : '🪔✨ ${s.t(Str.happyDeepavali)} 🎆🪔',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF3A1D00)),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(children: [
            Expanded(
              child: _Tile(
                key: const Key('daily'),
                color: kCoral,
                emoji: '🎁',
                title: s.t(Str.daily),
                sub: s.dailyDoneToday ? '✓ ${s.t(Str.dailyDone)}' : s.t(Str.dailySub),
                onTap: () => open(const PlayScreen(world: null, level: 0)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Tile(
                key: const Key('book'),
                color: const Color(0xFF8E44AD),
                emoji: '📒',
                title: s.t(Str.stickers),
                sub: '${s.stickers.length} / ${kStickers.length}',
                onTap: () => open(const StickerScreen()),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          _Tile(
            key: const Key('sprint'),
            color: const Color(0xFF2A6FDB),
            emoji: '⚡',
            title: s.t(Str.sprint),
            sub: '${s.t(Str.sprintSub)} · ${s.t(Str.best)} ${s.sprintBest}',
            onTap: () => open(const SprintScreen()),
          ),
          const SizedBox(height: 16),
          const Panel(child: Column(children: [RankCard(), SizedBox(height: 12), WeekLamps()])),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
              onPressed: s.toggleSound,
              icon: Icon(s.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded),
              label: Text(s.english ? 'Sound' : 'ஒலி'),
            ),
            const SizedBox(width: 12),
            TextButton.icon(
              key: const Key('parents'),
              style: TextButton.styleFrom(foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
              onPressed: () => open(const ParentsScreen()),
              icon: const Icon(Icons.lock_rounded),
              label: Text(s.t(Str.parents)),
            ),
          ]),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({super.key, required this.color, required this.emoji, required this.title, required this.sub, required this.onTap});
  final Color color;
  final String emoji, title, sub;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        elevation: 4,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(emoji, style: const TextStyle(fontSize: 34)),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, height: 1.15)),
              Text(sub, style: const TextStyle(color: Colors.white, fontSize: 14)),
            ]),
          ),
        ),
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
            BoxShadow(color: kGlow.withValues(alpha: .25 + .35 * c.value), blurRadius: 40 + 30 * c.value, spreadRadius: 4),
          ]),
          child: child,
        ),
        child: const MinnuView(size: 200),
      );
}
