import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/rewards.dart';
import 'art.dart';
import 'scenery.dart';
import 'theme.dart';

/// Top bar on the paper: a round back button, the title, the language toggle.
class TopBar extends StatelessWidget {
  const TopBar({super.key, this.showBack = true, this.title, this.color = kInk});
  final bool showBack;
  final Bi? title;

  /// The title's colour, such as a puzzle world's own colour.
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = title ?? Str.appName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(children: [
        if (showBack) ...[
          RoundButton(
            key: const Key('back'),
            icon: Icons.arrow_back_rounded,
            tooltip: s.english ? 'Back' : 'பின்செல்',
            onTap: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(s.t(t), maxLines: 1, style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w800, height: 1.1)),
            ),
          ]),
        ),
        const SizedBox(width: 8),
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
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 44, minWidth: 48),
            margin: const EdgeInsets.only(bottom: 3),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? kGlow : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kInk, width: 2.5),
              boxShadow: [if (selected) const BoxShadow(color: kInk, offset: Offset(0, 3))],
            ),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: kInk, fontSize: 15)),
          ),
        ),
      );
}

/// A round white button with an ink outline, for back, listen and the like.
class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.onTap, this.tooltip, this.color = Colors.white});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final Color color;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip ?? '',
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          label: tooltip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(bottom: 3),
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: kInk, width: 2.5),
                boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 3))],
              ),
              child: Icon(icon, color: kInk, size: 26),
            ),
          ),
        ),
      );
}

/// The white storybook card: ink outline and a hard ink shadow.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 7))],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: kInk, width: 2.5),
          ),
          // Material (not a coloured box) so taps show their ripple
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

/// Minnu with a speech bubble: main language large, other language small.
class Coach extends StatelessWidget {
  const Coach({super.key, required this.text, this.oops = false, this.hops = 0, this.misses = 0});
  final Bi text;
  final bool oops;
  final int hops;

  /// Counts misses, so Minnu wobbles again on each one.
  final int misses;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cheering = hops > 0 && !oops;
    return Row(children: [
      SizedBox(
        width: 76,
        height: 76,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned(left: -22, top: -22, child: SunBurst(size: 120, on: cheering)),
          HoppingMinnu(hops: hops, oops: oops, misses: misses, size: 76),
        ]),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.only(bottom: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: cheering ? const Color(0xFFD9F7E4) : (oops ? const Color(0xFFFFE6DC) : kPaper),
            border: Border.all(color: kInk, width: 2.5),
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 4))],
          ),
          child: Text(s.t(text), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, height: 1.15)),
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
  Widget build(BuildContext context) => StarRow(n, size: size + 2);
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
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: r.progress),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, child) => HoneyJar(fill: v, size: 56),
      ),
      const SizedBox(width: 12),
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
              builder: (context, v, child) =>
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: kInk, width: 2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: LinearProgressIndicator(value: v, minHeight: 10, color: kCoral, backgroundColor: const Color(0xFFF2E6CC)),
                  ),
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
            child: Diya(lit: on, size: 24),
          ),
      ]),
      Text('${s.t(Str.daysPlayed)}: ${s.days.length}', style: TextStyle(fontSize: 13, color: muted)),
    ]);
  }
}

/// Minnu that cheers each time [hops] changes and wobbles each time [misses] does.
class HoppingMinnu extends StatelessWidget {
  const HoppingMinnu({super.key, required this.hops, this.size = 64, this.oops = false, this.misses = 0});
  final int hops;
  final double size;
  final bool oops;
  final int misses;
  @override
  Widget build(BuildContext context) => MinnuView(
        size: size,
        mood: oops ? MinnuMood.oops : (hops > 0 ? MinnuMood.cheer : MinnuMood.happy),
        pulse: hops + misses,
      );
}
