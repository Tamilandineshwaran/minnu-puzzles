import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../logic/generators.dart';
import '../logic/models.dart';
import '../logic/rewards.dart';
import 'art.dart';
import 'common.dart';
import 'confetti.dart';
import 'result_screen.dart';
import 'scenery.dart';
import 'sfx.dart';
import 'voice.dart';
import 'theme.dart';

/// Plays one round (3 or 5 puzzles) of one world at one level.
/// world == null plays today's mix of five worlds.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.world, required this.level, this.seed, this.adaptive});
  final World? world;
  final int level;
  final int? seed; // fixed in tests; random in the app
  /// Ease off or step up inside a round. On by default in the app; off for
  /// fixed-seed tests that solve a precomputed round, unless they ask for it.
  final bool? adaptive;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  List<Puzzle> puzzles = const [];
  List<int> levels = const []; // the level each puzzle was made at (adaptive rounds move it)
  late int level;
  int index = 0, mistakes = 0, combo = 0, hops = 0, misses = 0;
  Bi coach = Str.hello;
  bool oops = false;
  bool demo = false; // first visit: one guided easy puzzle
  // hints for the current puzzle
  int wrongs = 0, bumps = 0;
  bool guide = false;
  final Set<int> faded = {};
  // adaptive difficulty: credit stays at [level], puzzles may move by [shift]
  int shift = 0, _good = 0, _bad = 0;
  bool _cheer = false;
  bool get _adaptive => widget.adaptive ?? widget.seed == null;
  Timer? _timer;
  final _rand = Random();
  final _confetti = GlobalKey<ConfettiLayerState>();

  int get _seed => widget.seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (puzzles.isNotEmpty) return;
    final s = AppScope.of(context);
    if (widget.world == null) {
      level = dailyLevel(s.totalStars);
      puzzles = makeDaily(s.today, level, history: s.history);
      levels = List.filled(puzzles.length, level);
    } else if (!s.seenDemo(widget.world!)) {
      level = widget.level;
      demo = true;
      guide = true;
      puzzles = [makeRound(widget.world!, 0, _seed, history: s.history).first];
      levels = const [0];
    } else {
      level = widget.level;
      _newRound(s);
    }
    _markShown(s);
    coach = demo ? Str.demoMsg : _counter();
    WidgetsBinding.instance.addPostFrameCallback((_) => _readQuestion());
  }

  void _newRound(AppState s) {
    puzzles = makeRound(widget.world!, level, _seed, history: s.history);
    levels = List.filled(puzzles.length, level);
  }

  /// The child now sees puzzles[index]: remember it so it is not served again.
  void _markShown(AppState s) => s.markShown(puzzles[index], levels[index]);

  Bi _counter() => ('${index + 1} / ${puzzles.length}', '${index + 1} / ${puzzles.length}');

  void _say(Bi text) {
    final s = AppScope.of(context);
    Voice.say(s.t(text), english: s.english, on: s.readAloud);
  }

  /// The child asked to hear it: say so when the phone has no voice for it.
  Future<void> _listen(Bi text) async {
    final s = AppScope.of(context);
    final spoken = await Voice.say(s.t(text), english: s.english, on: true);
    if (spoken || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(key: const Key('no-voice'), content: Text(s.t(Str.noVoice))));
  }

  void _readQuestion() {
    if (!mounted) return;
    final q = Str.ask(puzzles[index]);
    _say(demo ? (Str.demoMsg.$1 + ' ' + q.$1, Str.demoMsg.$2 + ' ' + q.$2) : q);
  }

  void _resetHints() {
    wrongs = 0;
    bumps = 0;
    guide = demo;
    faded.clear();
  }

  @override
  void dispose() {
    _timer?.cancel();
    Voice.stop();
    super.dispose();
  }

  void _wrong([Bi msg = Str.again]) {
    Sfx.oops(AppScope.of(context).sound);
    if (!demo) mistakes++;
    wrongs++;
    final p = puzzles[index];
    final pick = p is PatternPuzzle ||
        p is NumberPuzzle ||
        p is OddPuzzle ||
        p is TurnPuzzle ||
        p is CountPuzzle ||
        p is BalancePuzzle ||
        p is KolamPuzzle;
    if (pick && wrongs == 2) {
      final n = optionCount(p);
      final cand = [
        for (var i = 0; i < n; i++)
          if (i != answerOf(p) && !faded.contains(i)) i
      ];
      if (cand.length > 1) {
        faded.add(cand.first);
        msg = Str.hintFade;
      }
    } else if (wrongs >= (pick ? 3 : 2)) {
      guide = true;
      msg = Str.hintHand;
    }
    _say(msg);
    setState(() {
      combo = 0;
      coach = msg;
      oops = true;
      misses++;
    });
  }

  void _bump() {
    // a maze wall: no mistake counted
    Sfx.oops(AppScope.of(context).sound);
    bumps++;
    if (bumps >= 3) guide = true;
    setState(() {
      coach = bumps >= 3 ? Str.hintHand : Str.wall;
      oops = true;
      misses++;
    });
  }

  void _step() {
    Sfx.step(AppScope.of(context).sound);
    setState(() {}); // move the guide hand to the next step
  }

  void _skipDemo() {
    final s = AppScope.of(context);
    s.markDemoSeen(widget.world!);
    _timer?.cancel();
    setState(() {
      demo = false;
      _newRound(s);
      index = 0;
      _markShown(s);
      mistakes = 0;
      combo = 0;
      _resetHints();
      coach = _counter();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _readQuestion());
  }

  /// Two hard puzzles in a row: the rest get a level easier.
  /// Three perfect ones: the rest get a level harder. Stars still count for the chosen level.
  void _adapt() {
    if (!_adaptive || demo || widget.world == null || index + 1 >= puzzles.length) return;
    if (wrongs >= 2) {
      _bad++;
      _good = 0;
    } else if (wrongs == 0) {
      _good++;
      _bad = 0;
    } else {
      _good = 0;
      _bad = 0;
    }
    var change = 0;
    if (_bad >= 2 && level + shift > 0) {
      change = -1;
      _bad = 0;
    } else if (_good >= 3 && level + shift < kLevels - 1) {
      change = 1;
      _good = 0;
    }
    if (change == 0) return;
    shift += change;
    final s = AppScope.of(context);
    final fresh = makeRound(widget.world!, level + shift, _seed,
        history: s.history, avoid: [for (var k = 0; k <= index; k++) challengeId(puzzles[k])]);
    puzzles = [
      for (var k = 0; k < puzzles.length; k++) k <= index ? puzzles[k] : fresh[k % fresh.length],
    ];
    levels = [
      for (var k = 0; k < levels.length; k++) k <= index ? levels[k] : level + shift,
    ];
    if (change > 0) _cheer = true;
  }

  void _right([Bi? extra]) {
    final s = AppScope.of(context);
    if (demo) {
      s.markDemoSeen(widget.world!);
      Sfx.good(s.sound);
      _confetti.currentState?.burst(count: 26);
      _say(Str.yourTurn);
      setState(() {
        coach = Str.yourTurn;
        oops = false;
        hops++;
      });
      _timer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) _skipDemo();
      });
      return;
    }
    combo++;
    hops++;
    s.logSolved();
    var msg = extra ?? Str.good[_rand.nextInt(Str.good.length)];
    if (extra == null && combo == 3) msg = Str.combo3;
    if (extra == null && combo == 5) msg = Str.combo5;
    if (combo == 3 || combo == 5) {
      Sfx.combo(s.sound);
      _confetti.currentState?.burst(count: 70);
    } else {
      Sfx.good(s.sound);
      _confetti.currentState?.burst(count: 26);
    }
    if (extra != null) _say(extra);
    setState(() {
      coach = msg;
      oops = false;
    });
    _timer = Timer(Duration(milliseconds: extra != null ? 2200 : 1000), () {
      if (!mounted) return;
      if (index + 1 >= puzzles.length) {
        final reward = s.finishRound(widget.world, level, mistakes);
        Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => ResultScreen(world: widget.world, level: level, reward: reward),
        ));
      } else {
        _adapt();
        setState(() {
          index++;
          _markShown(s);
          _resetHints();
          coach = _cheer ? Str.harder : _counter();
          if (_cheer) _say(Str.harder);
          _cheer = false;
          oops = false;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) => _readQuestion());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = puzzles[index];
    final ask = Str.ask(p);
    final body = puzzleView(p, demo ? 1000 + index : index, // fresh widgets after the guided puzzle
        guide: guide,
        faded: faded,
        onRight: _right,
        onWrong: _wrong,
        onStep: _step,
        onBump: _bump,
        onHint: () => setState(() => coach = Str.pickCell));
    return PaperBackground(child: Scaffold(
      backgroundColor: Colors.transparent,
      body: ConfettiLayer(
        key: _confetti,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            TopBar(title: widget.world == null ? Str.dailyShort : Str.worlds[widget.world], color: worldColor(widget.world)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: HoneyProgress(done: index, total: puzzles.length),
                  ),
                ),
                AnimatedScale(
                  scale: combo >= 2 ? 1 : 0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  child: Container(
                    key: const Key('combo'),
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: kGlow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kInk, width: 2.5),
                      boxShadow: const [BoxShadow(color: kInk, offset: Offset(0, 3))],
                    ),
                    child: Text('✨ x$combo', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: kInk)),
                  ),
                ),
                if (demo)
                  TextButton(
                    key: const Key('skip-demo'),
                    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    onPressed: _skipDemo,
                    child: Text(s.t(Str.skip)),
                  ),
                const SizedBox(width: 6),
                RoundButton(
                  key: const Key('listen'),
                  tooltip: s.t(Str.listen),
                  onTap: () => _listen(ask),
                  icon: Icons.volume_up_rounded,
                ),
              ]),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(s.t(ask), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15)),
                const SizedBox(height: 14),
                body,
                const SizedBox(height: 16),
                Coach(text: coach, oops: oops, hops: hops, misses: misses),
              ]),
            ),
          ]),
        ),
      ),
    ));
  }
}

int optionCount(Puzzle p) => switch (p) {
      PatternPuzzle q => q.options.length,
      NumberPuzzle q => q.options.length,
      OddPuzzle q => q.items.length,
      TurnPuzzle q => q.options.length,
      CountPuzzle q => q.options.length,
      BalancePuzzle q => q.options.length,
      KolamPuzzle q => q.options.length,
      _ => 0,
    };

int answerOf(Puzzle p) => switch (p) {
      PatternPuzzle q => q.answer,
      NumberPuzzle q => q.answer,
      OddPuzzle q => q.answer,
      TurnPuzzle q => q.answer,
      CountPuzzle q => q.answer,
      BalancePuzzle q => q.answer,
      KolamPuzzle q => q.answer,
      _ => -1,
    };

/// A bouncing hand that shows where to tap, with a glow round the target.
class Guided extends StatelessWidget {
  const Guided({super.key, required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Stack(clipBehavior: Clip.none, children: [
      DecoratedBox(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: kGlow, blurRadius: 16, spreadRadius: 4)]),
        child: child,
      ),
      Positioned(
        right: -10,
        bottom: -22,
        child: IgnorePointer(
          child: _BouncingHand(still: still, key: const Key('guide-hand')),
        ),
      ),
    ]);
  }
}

class _BouncingHand extends StatefulWidget {
  const _BouncingHand({super.key, required this.still});
  final bool still;
  @override
  State<_BouncingHand> createState() => _BouncingHandState();
}

class _BouncingHandState extends State<_BouncingHand> with SingleTickerProviderStateMixin {
  late final AnimationController c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  @override
  void initState() {
    super.initState();
    if (!widget.still) c.repeat(reverse: true);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, child) => Transform.translate(offset: Offset(-6 * c.value, -10 * c.value), child: child),
        child: const Text('👆', style: TextStyle(fontSize: 38)),
      );
}

typedef RightFn = void Function([Bi? extra]);
typedef WrongFn = void Function([Bi msg]);

/// A big number, in Tamil numerals when a parent turned that on.
class NumText extends StatelessWidget {
  const NumText(this.value, {super.key, this.size = 32});
  final int value;
  final double size;
  @override
  Widget build(BuildContext context) => Text(AppScope.of(context).nf(value),
      semanticsLabel: '$value', style: TextStyle(fontSize: size, fontWeight: FontWeight.w800));
}

/// The widget that plays one puzzle. Shared by rounds, today's mix and Brain Sprint.
Widget puzzleView(Puzzle p, int index,
        {bool guide = false,
        Set<int> faded = const {},
        required RightFn onRight,
        required WrongFn onWrong,
        required VoidCallback onStep,
        required VoidCallback onBump,
        required VoidCallback onHint}) =>
    switch (p) {
      PatternPuzzle() ||
      NumberPuzzle() ||
      OddPuzzle() =>
        ChoiceView(key: ValueKey(index), puzzle: p, guide: guide, faded: faded, onRight: onRight, onWrong: onWrong),
      SizePuzzle q =>
        SizeView(key: ValueKey(index), puzzle: q, guide: guide, onRight: onRight, onWrong: onWrong, onStep: onStep),
      MazePuzzle q =>
        MazeView(key: ValueKey(index), puzzle: q, guide: guide, onRight: onRight, onBump: onBump, onStep: onStep),
      GridPuzzle q => GridPuzzleView(
          key: ValueKey(index),
          puzzle: q,
          guide: guide,
          onRight: onRight,
          onWrong: onWrong,
          onStep: onStep,
          onHint: onHint),
      TurnPuzzle q => PickOneView(
          key: ValueKey(index),
          header: Center(
              child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                      border: Border.all(color: kGlow, width: 3), borderRadius: BorderRadius.circular(16)),
                  child: TurnPicture(q.target, q.color, size: 110))),
          options: [for (final o in q.options) TurnPicture(o, q.color, size: 70)],
          answer: q.answer,
          guide: guide,
          faded: faded,
          onRight: onRight,
          onWrong: onWrong),
      CountPuzzle q => PickOneView(
          key: ValueKey(index),
          header: CountHeader(q),
          options: [for (final o in q.options) NumText(o)],
          answer: q.answer,
          guide: guide,
          faded: faded,
          onRight: onRight,
          onWrong: onWrong),
      KolamPuzzle q => PickOneView(
          key: ValueKey(index),
          header: Center(child: KolamPicture(n: q.n, cells: q.shown, vertical: q.vertical, hideOther: true, size: 150)),
          options: [for (final o in q.options) KolamPicture(n: q.n, cells: o, vertical: q.vertical, size: 96)],
          answer: q.answer,
          guide: guide,
          faded: faded,
          onRight: onRight,
          onWrong: onWrong),
      BalancePuzzle q => PickOneView(
          key: ValueKey(index),
          header: Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
            for (final sc in q.scales)
              ScaleView(
                left: q.items[sc.heavyLeft ? sc.heavy : sc.light],
                right: q.items[sc.heavyLeft ? sc.light : sc.heavy],
                leftHeavy: sc.heavyLeft,
                width: 150,
              ),
          ]),
          options: [for (final i in q.options) ShapeView(q.items[i], size: 64)],
          answer: q.answer,
          guide: guide,
          faded: faded,
          onRight: onRight,
          onWrong: onWrong),
    };

/// Pick one answer from a row of buttons, under an optional picture.
class PickOneView extends StatefulWidget {
  const PickOneView(
      {super.key,
      this.header,
      required this.options,
      required this.answer,
      required this.onRight,
      required this.onWrong,
      this.guide = false,
      this.faded = const {}});
  final bool guide;
  final Set<int> faded;
  final Widget? header;
  final List<Widget> options;
  final int answer;
  final RightFn onRight;
  final WrongFn onWrong;
  @override
  State<PickOneView> createState() => _PickOneViewState();
}

class _PickOneViewState extends State<PickOneView> {
  bool done = false;
  int? wrongPick;
  @override
  Widget build(BuildContext context) => Column(children: [
        if (widget.header != null) ...[widget.header!, const SizedBox(height: 16)],
        Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
          for (var i = 0; i < widget.options.length; i++)
            Guided(
                on: widget.guide && !done && i == widget.answer,
                child: Opacity(
                    opacity: widget.faded.contains(i) ? .2 : 1,
                    child: InkWell(
                      key: Key('opt-$i'),
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        if (done || widget.faded.contains(i)) return;
                        if (i == widget.answer) {
                          setState(() => done = true);
                          widget.onRight();
                        } else {
                          setState(() => wrongPick = i);
                          widget.onWrong();
                        }
                      },
                      child: Container(
                        width: 84,
                        constraints: const BoxConstraints(minHeight: 84),
                        padding: const EdgeInsets.all(6),
                        alignment: Alignment.center,
                        decoration: _cellDeco(context,
                            width: 3,
                            border: done && i == widget.answer
                                ? const Color(0xFF2A9D5C)
                                : (wrongPick == i ? kCoral : null)),
                        child: widget.options[i],
                      ),
                    ))),
        ]),
      ]);
}

/// The things to count, with "X = ?" or "X − Y = ?" on top.
class CountHeader extends StatelessWidget {
  const CountHeader(this.p, {super.key});
  final CountPuzzle p;
  Widget _pic(Thing t, double size) =>
      t.emoji != null ? Text(t.emoji!, style: TextStyle(fontSize: size * .8)) : ShapeView(t.token!, size: size);
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const big = TextStyle(fontSize: 30, fontWeight: FontWeight.w800);
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _pic(p.target, 44),
        if (p.diff) ...[const Text('  −  ', style: big), _pic(p.other!, 44)],
        const Text('  =  ?', style: big),
      ]),
      const SizedBox(height: 10),
      Container(
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            border: Border.all(color: cs.outlineVariant, width: 2),
            borderRadius: BorderRadius.circular(18)),
        child: Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
          for (final t in p.items) SizedBox(width: 44, height: 44, child: Center(child: _pic(t, 40))),
        ]),
      ),
    ]);
  }
}

BoxDecoration _cellDeco(BuildContext context, {Color? border, double width = 2, Color? fill}) {
  final line = border ?? kInk;
  return BoxDecoration(
    color: fill ?? (border == const Color(0xFF2A9D5C) ? const Color(0xFFD9F7E4) : Colors.white),
    border: Border.all(color: line, width: max(width, 2.5)),
    borderRadius: BorderRadius.circular(16),
    boxShadow: [BoxShadow(color: line, offset: const Offset(0, 4))],
  );
}

/// Patterns, number sequences and odd one out: pick one answer.
class ChoiceView extends StatefulWidget {
  const ChoiceView(
      {super.key,
      required this.puzzle,
      required this.onRight,
      required this.onWrong,
      this.guide = false,
      this.faded = const {}});
  final bool guide;
  final Set<int> faded;
  final Puzzle puzzle;
  final RightFn onRight;
  final WrongFn onWrong;
  @override
  State<ChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends State<ChoiceView> {
  bool done = false;
  int? wrongPick;

  Widget _cell(Object? v, double size) {
    final english = AppScope.of(context).english;
    if (v is Token) return ShapeView(v, size: size, english: english);
    return Text(AppScope.of(context).nf(v!),
        semanticsLabel: '$v', style: TextStyle(fontSize: size * 0.5, fontWeight: FontWeight.w800));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.puzzle;
    final english = AppScope.of(context).english;
    final List<Object?> seq = switch (p) { PatternPuzzle q => q.seq, NumberPuzzle q => q.seq, _ => const <Object?>[] };
    final List<Object> options = switch (p) {
      PatternPuzzle q => q.options,
      NumberPuzzle q => q.options,
      OddPuzzle q => q.items,
      _ => const <Object>[],
    };
    final int answer =
        switch (p) { PatternPuzzle q => q.answer, NumberPuzzle q => q.answer, OddPuzzle q => q.answer, _ => -1 };
    return Column(children: [
      if (seq.isNotEmpty)
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (final v in seq)
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: v == null ? _cellDeco(context, border: done ? kGlow : kCoral, width: 3) : _cellDeco(context),
              child: v == null
                  ? (done
                      ? _cell(options[answer], 46)
                      : const Text('?', style: TextStyle(fontSize: 28, color: kCoral, fontWeight: FontWeight.w800)))
                  : _cell(v, 46),
            ),
        ]),
      const SizedBox(height: 18),
      Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
        for (var i = 0; i < options.length; i++)
          Guided(
              on: widget.guide && !done && i == answer,
              child: Opacity(
                  opacity: widget.faded.contains(i) ? .2 : 1,
                  child: InkWell(
                    key: Key('opt-$i'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (done || widget.faded.contains(i)) return;
                      if (i == answer) {
                        setState(() => done = true);
                        widget.onRight(p is OddPuzzle ? Str.oddExplain(p) : null);
                      } else {
                        setState(() => wrongPick = i);
                        widget.onWrong();
                      }
                    },
                    child: Container(
                      width: 84,
                      constraints: const BoxConstraints(minHeight: 84),
                      padding: const EdgeInsets.all(6),
                      alignment: Alignment.center,
                      decoration: _cellDeco(context,
                          width: 3,
                          border: done && i == answer ? const Color(0xFF2A9D5C) : (wrongPick == i ? kCoral : null)),
                      child: switch (options[i]) {
                        Item it => Column(mainAxisSize: MainAxisSize.min, children: [
                            Text(it.emoji, style: const TextStyle(fontSize: 40)),
                            Text(english ? it.en : it.ta,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ]),
                        final o => _cell(o, 64),
                      },
                    ),
                  ))),
      ]),
    ]);
  }
}

/// Tap shapes in size order.
class SizeView extends StatefulWidget {
  const SizeView(
      {super.key,
      required this.puzzle,
      required this.onRight,
      required this.onWrong,
      required this.onStep,
      this.guide = false});
  final bool guide;
  final SizePuzzle puzzle;
  final RightFn onRight;
  final WrongFn onWrong;
  final VoidCallback onStep;
  @override
  State<SizeView> createState() => _SizeViewState();
}

class _SizeViewState extends State<SizeView> {
  int next = 0;
  @override
  Widget build(BuildContext context) {
    final p = widget.puzzle;
    return Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          for (var i = 0; i < p.items.length; i++)
            Builder(builder: (context) {
              final pos = p.answer.indexOf(i);
              final tapped = pos < next;
              return Guided(
                  on: widget.guide && next < p.answer.length && p.answer[next] == i,
                  child: InkWell(
                    key: Key('size-$i'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (tapped || next >= p.answer.length) return;
                      if (p.answer[next] == i) {
                        setState(() => next++);
                        if (next == p.answer.length) {
                          widget.onRight();
                        } else {
                          widget.onStep();
                        }
                      } else {
                        widget.onWrong();
                      }
                    },
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: _cellDeco(context, width: 3, border: tapped ? const Color(0xFF2A9D5C) : null),
                      child: Stack(children: [
                        Center(child: ShapeView(p.token, scale: p.items[i], size: 74)),
                        if (tapped)
                          Positioned(
                              top: 2,
                              right: 8,
                              child: Text('${pos + 1}',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
                      ]),
                    ),
                  ));
            }),
        ]);
  }
}

/// Move Minnu to the lamp with arrow buttons or swipes.
class MazeView extends StatefulWidget {
  const MazeView(
      {super.key,
      required this.puzzle,
      required this.onRight,
      required this.onBump,
      required this.onStep,
      this.guide = false});
  final bool guide;
  final MazePuzzle puzzle;
  final RightFn onRight;
  final VoidCallback onBump, onStep;
  @override
  State<MazeView> createState() => _MazeViewState();
}

class _MazeViewState extends State<MazeView> {
  int x = 0, y = 0;
  bool done = false;

  void move(Dir d) {
    final m = widget.puzzle;
    if (done) return;
    if (!m.canMove(x, y, d)) {
      widget.onBump();
      return;
    }
    setState(() {
      x += d.dx;
      y += d.dy;
    });
    if (m.isGoal(x, y)) {
      done = true;
      widget.onRight();
    } else {
      widget.onStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.puzzle;
    final cs = Theme.of(context).colorScheme;
    final wall = BorderSide(color: kSea, width: m.n > 5 ? 3 : 4);
    Offset start = Offset.zero;
    return Column(children: [
      GestureDetector(
        onPanStart: (d) => start = d.localPosition,
        onPanEnd: (d) {},
        onPanUpdate: (d) {
          final delta = d.localPosition - start;
          if (delta.distance < 30) return;
          move(delta.dx.abs() > delta.dy.abs()
              ? (delta.dx > 0 ? Dir.right : Dir.left)
              : (delta.dy > 0 ? Dir.down : Dir.up));
          start = d.localPosition;
        },
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(color: cs.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              for (var cy = 0; cy < m.n; cy++)
                Expanded(
                  child: Row(children: [
                    for (var cx = 0; cx < m.n; cx++)
                      Expanded(
                        child: LayoutBuilder(builder: (context, box) {
                          final w = m.walls[cy * m.n + cx];
                          return Container(
                            decoration: BoxDecoration(
                              border: Border(
                                top: w & kN != 0 ? wall : BorderSide.none,
                                right: w & kE != 0 ? wall : BorderSide.none,
                                bottom: w & kS != 0 ? wall : BorderSide.none,
                                left: w & kW != 0 ? wall : BorderSide.none,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: cx == x && cy == y
                                ? MinnuView(size: box.maxWidth * 0.9)
                                : (m.isGoal(cx, cy) ? LampView(size: box.maxWidth * 0.8) : null),
                          );
                        }),
                      ),
                  ]),
                ),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _arrow(Dir.left, Icons.arrow_back_rounded),
        Column(children: [
          _arrow(Dir.up, Icons.arrow_upward_rounded),
          const SizedBox(height: 6),
          _arrow(Dir.down, Icons.arrow_downward_rounded)
        ]),
        _arrow(Dir.right, Icons.arrow_forward_rounded),
      ]),
    ]);
  }

  Widget _arrow(Dir d, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Guided(
            on: widget.guide && !done && mazeNextDir(widget.puzzle, x, y) == d,
            child: IconButton.filled(
              key: Key('dir-${d.name}'),
              style: IconButton.styleFrom(backgroundColor: kSea, minimumSize: const Size(60, 56)),
              onPressed: () => move(d),
              icon: Icon(icon, color: Colors.white, size: 30),
              tooltip: d.name,
            )),
      );
}

/// Mini sudoku with shapes: pick an empty square, then a shape.
class GridPuzzleView extends StatefulWidget {
  const GridPuzzleView(
      {super.key,
      required this.puzzle,
      required this.onRight,
      required this.onWrong,
      required this.onHint,
      required this.onStep,
      this.guide = false});
  final bool guide;
  final GridPuzzle puzzle;
  final RightFn onRight;
  final WrongFn onWrong;
  final VoidCallback onHint, onStep;
  @override
  State<GridPuzzleView> createState() => _GridPuzzleViewState();
}

class _GridPuzzleViewState extends State<GridPuzzleView> {
  late List<int?> board = List.of(widget.puzzle.puzzle);
  late int? sel = board.indexOf(null) >= 0 ? board.indexOf(null) : null;
  bool done = false;

  void place(int k) {
    final p = widget.puzzle;
    if (done) return;
    final i = sel;
    if (i == null || board[i] != null) {
      widget.onHint();
      return;
    }
    if (p.solution[i] == k) {
      setState(() {
        board[i] = k;
        final e = board.indexOf(null);
        sel = e >= 0 ? e : null;
      });
      if (sel == null) {
        done = true;
        widget.onRight();
      } else {
        widget.onStep();
      }
    } else {
      widget.onWrong();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.puzzle;
    final cs = Theme.of(context).colorScheme;
    final english = AppScope.of(context).english;
    return Column(children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: AspectRatio(
          aspectRatio: 1,
          child: Column(children: [
            for (var y = 0; y < p.n; y++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: p.boxes && y == 1 ? 8 : 3),
                  child: Row(children: [
                    for (var x = 0; x < p.n; x++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: p.boxes && x == 1 ? 8 : 3),
                          child: InkWell(
                            key: Key('cell-${y * p.n + x}'),
                            onTap: p.puzzle[y * p.n + x] != null || board[y * p.n + x] != null
                                ? null
                                : () => setState(() => sel = y * p.n + x),
                            child: Container(
                              decoration: _cellDeco(context,
                                  border: sel == y * p.n + x ? kCoral : null,
                                  width: sel == y * p.n + x ? 3 : 2,
                                  fill: p.puzzle[y * p.n + x] != null ? cs.outlineVariant.withValues(alpha: .5) : null),
                              alignment: Alignment.center,
                              child: board[y * p.n + x] == null
                                  ? null
                                  : LayoutBuilder(
                                      builder: (c, b) => ShapeView(p.symbols[board[y * p.n + x]!],
                                          size: b.maxWidth * 0.8, english: english)),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      Wrap(spacing: 12, alignment: WrapAlignment.center, children: [
        for (var k = 0; k < p.symbols.length; k++)
          Guided(
              on: widget.guide && !done && sel != null && p.solution[sel!] == k,
              child: InkWell(
                key: Key('sym-$k'),
                borderRadius: BorderRadius.circular(16),
                onTap: () => place(k),
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: _cellDeco(context, width: 3),
                  alignment: Alignment.center,
                  child: ShapeView(p.symbols[k], size: 60, english: english),
                ),
              )),
      ]),
    ]);
  }
}
