import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/generators.dart';
import '../logic/models.dart';
import 'common.dart';
import 'confetti.dart';
import 'play_screen.dart';
import 'scenery.dart';
import 'sfx.dart';
import 'theme.dart';

/// Brain Sprint: as many puzzles as you can in 60 seconds. They get harder
/// every 4 right answers, and right answers in a row score extra.
class SprintScreen extends StatefulWidget {
  const SprintScreen({super.key, this.seed});
  final int? seed;
  @override
  State<SprintScreen> createState() => _SprintScreenState();
}

class _SprintScreenState extends State<SprintScreen> {
  late Gen g;
  late Puzzle puzzle;
  int index = 0, correct = 0, score = 0, combo = 0, hops = 0, misses = 0;
  int msLeft = kSprintSeconds * 1000;
  bool over = false, newBest = false, oops = false;
  RoundReward? reward;
  Bi coach = Str.sprintSub;
  Timer? _tick, _next;
  int wrongs = 0;
  bool guide = false;
  final Set<int> faded = {};
  final _confetti = GlobalKey<ConfettiLayerState>();

  bool _started = false;
  final Set<String> _used = {}; // challenges given in this sprint

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _start();
  }

  /// Makes the next puzzle, skipping challenges already given, and remembers it.
  Puzzle _nextPuzzle() {
    final s = AppScope.of(context);
    final p = makeSprintPuzzle(correct, g, history: s.history, used: _used);
    s.markShown(p, sprintLevel(correct));
    return p;
  }

  void _start() {
    g = Gen(widget.seed ?? Random().nextInt(1 << 31));
    _used.clear();
    index = correct = score = combo = 0;
    puzzle = _nextPuzzle();
    msLeft = kSprintSeconds * 1000;
    over = newBest = oops = false;
    reward = null;
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted || over) return;
      setState(() => msLeft -= 200);
      if (msLeft <= 0) _end();
    });
  }

  void _end() {
    if (over) return;
    _tick?.cancel();
    _next?.cancel();
    final s = AppScope.of(context);
    final (best, r) = s.finishSprint(score);
    setState(() {
      over = true;
      newBest = best;
      reward = r;
    });
    Sfx.win(s.sound);
    _confetti.currentState?.burst(count: best ? 200 : 120);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _next?.cancel();
    super.dispose();
  }

  void _right([Bi? extra]) {
    final s = AppScope.of(context);
    AppScope.of(context).logSolved();
    combo++;
    correct++;
    hops++;
    score += sprintPoints(combo);
    if (combo == 3 || combo == 5) {
      Sfx.combo(s.sound);
      _confetti.currentState?.burst(count: 60);
    } else {
      Sfx.good(s.sound);
      _confetti.currentState?.burst(count: 20);
    }
    setState(() {
      oops = false;
      coach = combo >= 3 ? Str.combo3 : Str.good[correct % Str.good.length];
    });
    _next = Timer(Duration(milliseconds: extra != null ? 900 : 450), () {
      if (!mounted || over) return;
      setState(() {
        index++;
        puzzle = _nextPuzzle();
        wrongs = 0;
        guide = false;
        faded.clear();
      });
    });
  }

  void _wrong([Bi msg = Str.again]) {
    Sfx.oops(AppScope.of(context).sound);
    wrongs++;
    if (wrongs == 2 && optionCount(puzzle) > 2) {
      faded.add([
        for (var i = 0; i < optionCount(puzzle); i++)
          if (i != answerOf(puzzle)) i
      ].first);
      msg = Str.hintFade;
    } else if (wrongs >= 3) {
      guide = true;
      msg = Str.hintHand;
    }
    setState(() {
      combo = 0;
      oops = true;
      misses++;
      coach = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return PaperBackground(child: Scaffold(
      backgroundColor: Colors.transparent,
      body: ConfettiLayer(
        key: _confetti,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            const TopBar(title: Str.sprint, color: Color(0xFF2A6FDB)),
            if (over) _result(s) else ..._playing(s),
          ]),
        ),
      ),
    ));
  }

  List<Widget> _playing(AppState s) {
    final ask = Str.ask(puzzle);
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border.all(color: kInk, width: 2.5), borderRadius: BorderRadius.circular(10)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: msLeft / (kSprintSeconds * 1000),
                    minHeight: 14,
                    color: msLeft < 10000 ? kCoral : kGlow,
                    backgroundColor: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text('${(msLeft / 1000).ceil()}s',
              style: const TextStyle(color: kInk, fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(width: 8),
          _chip('⚡ $score', const Key('sprint-score')),
          if (combo >= 2) ...[const SizedBox(width: 6), _chip('✨ x$combo', const Key('combo'))],
        ]),
      ),
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(s.t(ask), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15)),
          const SizedBox(height: 14),
          puzzleView(puzzle, index,
              guide: guide,
              faded: faded,
              onRight: _right,
              onWrong: _wrong,
              onStep: () => Sfx.step(s.sound),
              onBump: () => _wrong(Str.wall),
              onHint: () {}),
          const SizedBox(height: 16),
          Coach(text: coach, oops: oops, hops: hops, misses: misses),
        ]),
      ),
    ];
  }

  Widget _chip(String text, Key key) => Container(
        key: key,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        margin: const EdgeInsets.only(bottom: 3),
        decoration: BoxDecoration(
          color: kGlow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kInk, width: 2.5),
          boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 3))],
        ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: kInk)),
      );

  Widget _result(AppState s) {
    final r = reward!;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Panel(
        key: const Key('sprint-result'),
        child: Column(children: [
          SizedBox(
            width: 140,
            height: 130,
            child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
              Positioned(left: -20, top: -24, child: SunBurst(size: 180, on: score > 0)),
              const HoppingMinnu(hops: 1, size: 120),
            ]),
          ),
          Text(s.t(Str.timeUp), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          Text('⚡ $score', style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800, color: kStar)),
          Text(newBest ? '🏆 ${s.t(Str.newBest)}' : '${s.t(Str.best)}: ${s.sprintBest}',
              key: const Key('sprint-best'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          Text('${s.t(Str.solved)}: $correct'),
          if (r.sticker != null) ...[
            const SizedBox(height: 8),
            Text('${r.sticker!.emoji}  ${s.t(Str.newSticker)} ${s.english ? r.sticker!.en : r.sticker!.ta}',
                style: const TextStyle(fontSize: 18)),
          ],
          const SizedBox(height: 12),
          const RankCard(),
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
            FilledButton(
              key: const Key('sprint-again'),
              onPressed: () => setState(_start),
              child: Text(s.t(Str.replay)),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(48, 52)),
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
              child: Text(s.t(Str.home)),
            ),
          ]),
          if (r.breakDue) ...[
            const SizedBox(height: 12),
            Text(s.t(Str.breakText), key: const Key('break'), textAlign: TextAlign.center),
          ],
        ]),
      ),
    );
  }
}
