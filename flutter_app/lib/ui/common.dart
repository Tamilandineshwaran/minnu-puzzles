import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/rewards.dart';
import 'art.dart';
import 'theme.dart';

/// Top bar on the sea-coloured background: back button, title, language toggle.
class TopBar extends StatelessWidget {
  const TopBar({super.key, this.showBack = true, this.title});
  final bool showBack;
  final Bi? title;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = title ?? Str.appName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(children: [
        if (showBack)
          IconButton(
            key: const Key('back'),
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 30),
            tooltip: s.english ? 'Back' : 'பின்செல்',
          ),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t(t), style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800, height: 1.1)),
            Text(s.t2(t), style: const TextStyle(color: Colors.white70, fontSize: 14)),
          ]),
        ),
        _LangChip(label: 'தமிழ்', selected: !s.english, onTap: () => s.setEnglish(false)),
        const SizedBox(width: 6),
        _LangChip(label: 'English', selected: s.english, onTap: () => s.setEnglish(true)),
      ]),
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? kGlow : Colors.white24,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(label,
                  style: TextStyle(fontWeight: FontWeight.w700, color: selected ? const Color(0xFF3A2A00) : Colors.white)),
            ),
          ),
        ),
      );
}

/// Rounded cream card with a darker sea shadow.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [BoxShadow(color: kSeaDark, offset: Offset(0, 8))],
        ),
        child: child,
      );
}

/// Minnu with a speech bubble: main language large, other language small.
class Coach extends StatelessWidget {
  const Coach({super.key, required this.text, this.oops = false, this.hops = 0});
  final Bi text;
  final bool oops;
  final int hops;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    return Row(children: [
      HoppingMinnu(hops: hops, oops: oops),
      const SizedBox(width: 10),
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            border: Border.all(color: cs.outlineVariant, width: 2),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.t(text), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
            Text(s.t2(text), style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: 0.65))),
          ]),
        ),
      ),
    ]);
  }
}

class StarsText extends StatelessWidget {
  const StarsText(this.n, {super.key, this.size = 14});
  final int n;
  final double size;
  @override
  Widget build(BuildContext context) => Text('${'★' * n}${'☆' * (3 - n)}',
      semanticsLabel: '$n / 3', style: TextStyle(color: kStar, fontSize: size, letterSpacing: 1));
}

/// Minnu's rank, with a bar towards the next one.
class RankCard extends StatelessWidget {
  const RankCard({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cs = Theme.of(context).colorScheme;
    final r = rankFor(s.totalStars);
    return Row(children: [
      Container(
        decoration: const BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [Color(0x99FFD84D), Color(0x00FFD84D)])),
        child: const MinnuView(size: 60),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s.english ? r.rank.en : r.rank.ta, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: r.progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, child) => LinearProgressIndicator(value: v, minHeight: 14, color: kCoral, backgroundColor: cs.outlineVariant),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '★ ${s.totalStars} ${s.t(Str.starsWord)}'
            '${r.next == null ? '' : ' · ${r.toNext} ${s.t(Str.moreTo)} ${s.english ? r.next!.en : r.next!.ta}'}',
            style: TextStyle(fontSize: 13, color: cs.onSurface.withValues(alpha: .7)),
          ),
        ]),
      ),
    ]);
  }
}

/// Seven little lamps, one for each of the last 7 days played.
class WeekLamps extends StatelessWidget {
  const WeekLamps({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final lamps = weekLamps(s.days, s.now());
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: .7);
    return Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, runSpacing: 6, children: [
      Text(s.t(Str.week), style: TextStyle(fontSize: 13, color: muted)),
      Row(mainAxisSize: MainAxisSize.min, children: [
        for (final on in lamps)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Opacity(
              opacity: on ? 1 : .3,
              child: ColorFiltered(
                colorFilter: on
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.matrix([.33, .33, .33, 0, 0, .33, .33, .33, 0, 0, .33, .33, .33, 0, 0, 0, 0, 0, 1, 0]),
                child: const Text('🪔', style: TextStyle(fontSize: 22)),
              ),
            ),
          ),
      ]),
      Text('${s.t(Str.daysPlayed)}: ${s.days.length}', style: TextStyle(fontSize: 13, color: muted)),
    ]);
  }
}

/// Minnu that hops each time [hops] changes.
class HoppingMinnu extends StatelessWidget {
  const HoppingMinnu({super.key, required this.hops, this.size = 64, this.oops = false});
  final int hops;
  final double size;
  final bool oops;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return TweenAnimationBuilder<double>(
      key: ValueKey(hops),
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 600),
      builder: (_, t, child) => Transform.translate(offset: Offset(0, -14 * sin(t * pi)), child: child),
      child: MinnuView(size: size, oops: oops),
    );
  }
}
