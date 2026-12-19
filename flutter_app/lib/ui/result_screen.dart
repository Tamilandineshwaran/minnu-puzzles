import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/models.dart';
import 'common.dart';
import 'confetti.dart';
import 'play_screen.dart';
import 'sfx.dart';
import 'theme.dart';
import 'worlds_screen.dart';
import '../logic/rewards.dart';

/// End of a round: stars pop in, a new sticker, rank progress and,
/// after a while of play, a gentle break reminder.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.world, required this.level, required this.reward});
  final World? world; // null = today's mix
  final int level;
  final RoundReward reward;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final _confetti = GlobalKey<ConfettiLayerState>();
  late bool showBreak = widget.reward.breakDue;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final on = AppScope.of(context).sound;
      Sfx.win(on);
      _confetti.currentState?.burst(count: 120);
      if (widget.reward.sticker != null) {
        Future.delayed(const Duration(milliseconds: 900), () => mounted ? Sfx.sticker(on) : null);
      }
    });
  }

  Sticker? bonusSticker;

  /// Leaving the result screen is the one place a full-screen ad may show,
  /// at most every few rounds (see services/ads.dart).
  Future<void> _leave(void Function(NavigatorState nav) go) async {
    final nav = Navigator.of(context);
    await AppScope.of(context).ads.maybeShowBreakAd();
    if (mounted) go(nav);
  }

  void _play(int level) => _leave((nav) => nav.pushReplacement(MaterialPageRoute(builder: (_) => PlayScreen(world: widget.world, level: level))));

  Future<void> _bonus() async {
    final s = AppScope.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(s.t(Str.bonusTitle)),
        content: Text(s.t(Str.bonusText)),
        actions: [
          TextButton(key: const Key('bonus-no'), onPressed: () => Navigator.of(d).pop(false), child: Text(s.t(Str.noThanks))),
          FilledButton(key: const Key('bonus-yes'), onPressed: () => Navigator.of(d).pop(true), child: Text(s.t(Str.watch))),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    if (await s.ads.playBonus() && mounted) {
      final st = s.addBonusSticker();
      Sfx.sticker(s.sound);
      setState(() => bonusSticker = st);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final r = widget.reward;
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    Widget popIn(Widget child, int delayMs) => TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: Duration(milliseconds: 500 + delayMs),
          curve: Interval(delayMs / (500 + delayMs), 1, curve: Curves.elasticOut),
          builder: (_, v, c) => Transform.scale(scale: v, child: c),
          child: child,
        );
    return Scaffold(
      backgroundColor: worldColor(widget.world),
      body: ConfettiLayer(
        key: _confetti,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            TopBar(title: widget.world == null ? Str.dailyShort : Str.worlds[widget.world]),
            const SizedBox(height: 12),
            if (showBreak)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Panel(
                  key: const Key('break'),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.t(Str.breakTitle), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    Text(s.t(Str.breakText), style: const TextStyle(fontSize: 17)),
                    const SizedBox(height: 10),
                    Wrap(spacing: 10, runSpacing: 10, children: [
                      FilledButton(
                        key: const Key('take-break'),
                        style: FilledButton.styleFrom(backgroundColor: kCoral),
                        onPressed: () {
                          s.tookBreak();
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        child: Text(s.t(Str.takeBreak)),
                      ),
                      OutlinedButton(
                        key: const Key('one-more'),
                        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
                        onPressed: () {
                          s.tookBreak();
                          setState(() => showBreak = false);
                        },
                        child: Text(s.t(Str.oneMore)),
                      ),
                    ]),
                  ]),
                ),
              ),
            Panel(
              child: Column(children: [
                const HoppingMinnu(hops: 1, size: 130),
                Text(s.t(Str.done), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                Row(mainAxisAlignment: MainAxisAlignment.center, key: const Key('result-stars'), children: [
                  for (var i = 0; i < 3; i++)
                    popIn(Text(i < r.stars ? '★' : '☆', style: const TextStyle(fontSize: 60, color: kStar)), 250 * i),
                ]),
                const SizedBox(height: 6),
                if (r.sticker != null)
                  Row(mainAxisAlignment: MainAxisAlignment.center, key: const Key('new-sticker'), children: [
                    popIn(Text(r.sticker!.emoji, style: const TextStyle(fontSize: 60)), 700),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.t(Str.newSticker), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        Text(s.english ? r.sticker!.en : r.sticker!.ta, style: const TextStyle(fontSize: 16)),
                      ]),
                    ),
                  ])
                else
                  Text(s.t(Str.allStickers), style: const TextStyle(fontWeight: FontWeight.w800)),
                if (bonusSticker != null)
                  Text('${bonusSticker!.emoji} ${s.t(Str.bonusGot)}', key: const Key('bonus-got'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))
                else if (s.ads.bonusReady && nextSticker(s.stickers) != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton(key: const Key('bonus-video'), onPressed: _bonus, child: Text(s.t(Str.bonus))),
                  ),
                const SizedBox(height: 14),
                const RankCard(),
                const SizedBox(height: 16),
                Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                  if (widget.world != null)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
                      onPressed: () => _play(widget.level),
                      child: Text(s.t(Str.replay)),
                    ),
                  if (widget.world != null && widget.level < kLevels - 1)
                    FilledButton(
                      key: const Key('next-level'),
                      style: FilledButton.styleFrom(backgroundColor: kCoral),
                      onPressed: () => _play(widget.level + 1),
                      child: Text(s.t(Str.next)),
                    ),
                  OutlinedButton(
                    key: const Key('done-home'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
                    onPressed: () => _leave((nav) => widget.world == null
                        ? nav.popUntil((route) => route.isFirst)
                        : nav.pushReplacement(MaterialPageRoute(builder: (_) => const WorldsScreen()))),
                    child: Text(s.t(widget.world == null ? Str.home : Str.pick)),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
