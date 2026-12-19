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
import 'sfx.dart';
import 'theme.dart';

/// Plays one round (3 or 5 puzzles) of one world at one level.
/// world == null plays today's mix of five worlds.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.world, required this.level, this.seed});
  final World? world;
  final int level;
  final int? seed; // fixed in tests; random in the app

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  List<Puzzle> puzzles = const [];
  late int level;
  int index = 0, mistakes = 0, combo = 0, hops = 0;
  Bi coach = Str.hello;
  bool oops = false;
  Timer? _timer;
  final _rand = Random();
  final _confetti = GlobalKey<ConfettiLayerState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (puzzles.isNotEmpty) return;
    final s = AppScope.of(context);
    if (widget.world == null) {
      level = dailyLevel(s.totalStars);
      puzzles = makeDaily(s.today, level);
    } else {
      level = widget.level;
      puzzles = makeRound(widget.world!, level, widget.seed ?? DateTime.now().microsecondsSinceEpoch & 0x7fffffff);
    }
    coach = ('${index + 1} / ${puzzles.length}', '${index + 1} / ${puzzles.length}');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wrong([Bi msg = Str.again]) {
    Sfx.oops(AppScope.of(context).sound);
    mistakes++;
    setState(() {
      combo = 0;
      coach = msg;
      oops = true;
    });
  }

  void _bump() { // a maze wall: no mistake counted
    Sfx.oops(AppScope.of(context).sound);
    setState(() {
      coach = Str.wall;
      oops = true;
    });
  }

  void _step() => Sfx.step(AppScope.of(context).sound);

  void _right([Bi? extra]) {
    final s = AppScope.of(context);
    combo++;
    hops++;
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
        setState(() {
          index++;
          coach = ('${index + 1} / ${puzzles.length}', '${index + 1} / ${puzzles.length}');
          oops = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = puzzles[index];
    final ask = Str.ask(p);
    final body = puzzleView(p, index,
        onRight: _right, onWrong: _wrong, onStep: _step, onBump: _bump, onHint: () => setState(() => coach = Str.pickCell));
    return Scaffold(
      backgroundColor: worldColor(widget.world),
      body: ConfettiLayer(
        key: _confetti,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(14), children: [
            TopBar(title: widget.world == null ? Str.dailyShort : Str.worlds[widget.world]),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                for (var i = 0; i < puzzles.length; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(color: i < index ? kGlow : Colors.white24, borderRadius: BorderRadius.circular(6)),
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
                    decoration: BoxDecoration(color: kGlow, borderRadius: BorderRadius.circular(14)),
                    child: Text('✨ x$combo', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Color(0xFF3A2A00))),
                  ),
                ),
              ]),
            ),
            Panel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(s.t(ask), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, height: 1.15)),
                const SizedBox(height: 14),
                body,
                const SizedBox(height: 16),
                Coach(text: coach, oops: oops, hops: hops),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

typedef RightFn = void Function([Bi? extra]);
typedef WrongFn = void Function([Bi msg]);

/// The widget that plays one puzzle. Shared by rounds, today's mix and Brain Sprint.
Widget puzzleView(Puzzle p, int index,
        {required RightFn onRight,
        required WrongFn onWrong,
        required VoidCallback onStep,
        required VoidCallback onBump,
        required VoidCallback onHint}) =>
    switch (p) {
      PatternPuzzle() || NumberPuzzle() || OddPuzzle() => ChoiceView(key: ValueKey(index), puzzle: p, onRight: onRight, onWrong: onWrong),
      SizePuzzle q => SizeView(key: ValueKey(index), puzzle: q, onRight: onRight, onWrong: onWrong, onStep: onStep),
      MazePuzzle q => MazeView(key: ValueKey(index), puzzle: q, onRight: onRight, onBump: onBump, onStep: onStep),
      GridPuzzle q => GridPuzzleView(key: ValueKey(index), puzzle: q, onRight: onRight, onWrong: onWrong, onStep: onStep, onHint: onHint),
      TurnPuzzle q => PickOneView(
          key: ValueKey(index),
          header: Center(child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(border: Border.all(color: kGlow, width: 3), borderRadius: BorderRadius.circular(16)), child: TurnPicture(q.target, q.color, size: 110))),
          options: [for (final o in q.options) TurnPicture(o, q.color, size: 70)],
          answer: q.answer,
          onRight: onRight,
          onWrong: onWrong),
      CountPuzzle q => PickOneView(
          key: ValueKey(index),
          header: CountHeader(q),
          options: [for (final o in q.options) Text('$o', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800))],
          answer: q.answer,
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
          onRight: onRight,
          onWrong: onWrong),
    };

/// Pick one answer from a row of buttons, under an optional picture.
class PickOneView extends StatefulWidget {
  const PickOneView({super.key, this.header, required this.options, required this.answer, required this.onRight, required this.onWrong});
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
            InkWell(
              key: Key('opt-$i'),
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                if (done) return;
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
                    width: 3, border: done && i == widget.answer ? const Color(0xFF2A9D5C) : (wrongPick == i ? kCoral : null)),
                child: widget.options[i],
              ),
            ),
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
        decoration: BoxDecoration(color: cs.surfaceContainerHighest, border: Border.all(color: cs.outlineVariant, width: 2), borderRadius: BorderRadius.circular(18)),
        child: Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
          for (final t in p.items) SizedBox(width: 44, height: 44, child: Center(child: _pic(t, 40))),
        ]),
      ),
    ]);
  }
}

BoxDecoration _cellDeco(BuildContext context, {Color? border, double width = 2, Color? fill}) {
  final cs = Theme.of(context).colorScheme;
  return BoxDecoration(
    color: fill ?? cs.surfaceContainerHighest,
    border: Border.all(color: border ?? cs.outlineVariant, width: width),
    borderRadius: BorderRadius.circular(16),
  );
}

/// Patterns, number sequences and odd one out: pick one answer.
class ChoiceView extends StatefulWidget {
  const ChoiceView({super.key, required this.puzzle, required this.onRight, required this.onWrong});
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
    return Text('$v', style: TextStyle(fontSize: size * 0.5, fontWeight: FontWeight.w800));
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
    final int answer = switch (p) { PatternPuzzle q => q.answer, NumberPuzzle q => q.answer, OddPuzzle q => q.answer, _ => -1 };
    return Column(children: [
      if (seq.isNotEmpty)
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (final v in seq)
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: v == null
                  ? _cellDeco(context, border: done ? kGlow : kCoral, width: 3)
                  : _cellDeco(context),
              child: v == null
                  ? (done ? _cell(options[answer], 46) : const Text('?', style: TextStyle(fontSize: 28, color: kCoral, fontWeight: FontWeight.w800)))
                  : _cell(v, 46),
            ),
        ]),
      const SizedBox(height: 18),
      Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: [
        for (var i = 0; i < options.length; i++)
          InkWell(
            key: Key('opt-$i'),
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              if (done) return;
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
                    Text(english ? it.en : it.ta, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                final o => _cell(o, 64),
              },
            ),
          ),
      ]),
    ]);
  }
}

/// Tap shapes in size order.
class SizeView extends StatefulWidget {
  const SizeView({super.key, required this.puzzle, required this.onRight, required this.onWrong, required this.onStep});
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
    return Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.end, children: [
      for (var i = 0; i < p.items.length; i++)
        Builder(builder: (context) {
          final pos = p.answer.indexOf(i);
          final tapped = pos < next;
          return InkWell(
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
                  Positioned(top: 2, right: 8, child: Text('${pos + 1}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18))),
              ]),
            ),
          );
        }),
    ]);
  }
}

/// Move Minnu to the lamp with arrow buttons or swipes.
class MazeView extends StatefulWidget {
  const MazeView({super.key, required this.puzzle, required this.onRight, required this.onBump, required this.onStep});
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
          move(delta.dx.abs() > delta.dy.abs() ? (delta.dx > 0 ? Dir.right : Dir.left) : (delta.dy > 0 ? Dir.down : Dir.up));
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
        Column(children: [_arrow(Dir.up, Icons.arrow_upward_rounded), const SizedBox(height: 6), _arrow(Dir.down, Icons.arrow_downward_rounded)]),
        _arrow(Dir.right, Icons.arrow_forward_rounded),
      ]),
    ]);
  }

  Widget _arrow(Dir d, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: IconButton.filled(
          key: Key('dir-${d.name}'),
          style: IconButton.styleFrom(backgroundColor: kSea, minimumSize: const Size(60, 56)),
          onPressed: () => move(d),
          icon: Icon(icon, color: Colors.white, size: 30),
          tooltip: d.name,
        ),
      );
}

/// Mini sudoku with shapes: pick an empty square, then a shape.
class GridPuzzleView extends StatefulWidget {
  const GridPuzzleView({super.key, required this.puzzle, required this.onRight, required this.onWrong, required this.onHint, required this.onStep});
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
                                  : LayoutBuilder(builder: (c, b) => ShapeView(p.symbols[board[y * p.n + x]!], size: b.maxWidth * 0.8, english: english)),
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
          InkWell(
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
          ),
      ]),
    ]);
  }
}
