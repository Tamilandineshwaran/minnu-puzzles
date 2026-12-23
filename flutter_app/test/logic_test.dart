import 'package:flutter_test/flutter_test.dart';
import 'package:minnu_puzzles/logic/data.dart';
import 'package:minnu_puzzles/logic/generators.dart';
import 'package:minnu_puzzles/logic/history.dart';
import 'package:minnu_puzzles/logic/models.dart';
import 'package:minnu_puzzles/logic/rewards.dart';

final seeds = List.generate(200, (i) => i * 7919 + 13);

void main() {
  freshTests();
  test('patterns: one option completes the repeating unit', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).pattern(lvl);
        expect(p.options.toSet().length, p.options.length);
        expect(p.options.length, const [3, 4, 4, 5][lvl]);
        final u = p.unit.length;
        bool completes(Token t) {
          final f = [...p.seq]..[p.blank] = t;
          for (var i = u; i < f.length; i++) {
            if (f[i] != f[i - u]) return false;
          }
          return true;
        }

        expect(p.options.where(completes).length, 1);
        expect(completes(p.options[p.answer]), isTrue);
        expect(p.seq.length, inInclusiveRange(4, 10));
      }
    }
  });

  test('numbers: constant step, one answer, no negatives', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).number(lvl);
        final f = [...p.seq]..[p.blank] = p.options[p.answer];
        expect(f.length, inInclusiveRange(4, 6));
        for (var i = 1; i < f.length; i++) {
          expect(p.mul ? f[i]! ~/ f[i - 1]! : f[i]! - f[i - 1]!, p.step);
          if (p.mul) expect(f[i]! % f[i - 1]!, 0);
        }
        expect(f.every((v) => v! >= 0), isTrue);
        expect(p.options.every((v) => v >= 0), isTrue);
        expect(p.options.toSet().length, p.options.length);
        if (lvl == 0) expect(f.every((v) => v! <= 100), isTrue);
      }
    }
  });

  test('every emoji belongs to one category only', () {
    final all = [for (final c in kCategories) ...c.items.map((i) => i.emoji)];
    expect(all.toSet().length, all.length);
  });

  test('odd one out: exactly one item outside the group', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).odd(lvl);
        expect(p.items.length, const [4, 5, 5, 6][lvl]);
        final inGroup = p.items.where(p.group.items.contains).toList();
        expect(inGroup.length, p.items.length - 1);
        expect(inGroup.contains(p.items[p.answer]), isFalse);
        if (lvl >= 2) {
          expect(p.group.family, p.odd.family);
        } else {
          expect(p.group.family, isNot(p.odd.family));
        }
      }
    }
  });

  test('size: answer sorts the sizes, display is shuffled', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).size(lvl);
        final tapped = p.answer.map((i) => p.items[i]).toList();
        for (var i = 1; i < tapped.length; i++) {
          expect(p.ascending ? tapped[i] > tapped[i - 1] : tapped[i] < tapped[i - 1], isTrue);
        }
        final sorted = [...p.items]..sort();
        expect(p.items, isNot(equals(sorted)));
      }
    }
  });

  test('maze: perfect maze with a reachable lamp', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds.take(80)) {
        final m = Gen(s).maze(lvl);
        expect(solveMaze(m), greaterThanOrEqualTo(2 * (m.n - 1)));
        var open = 0;
        for (var y = 0; y < m.n; y++) {
          for (var x = 0; x < m.n; x++) {
            if (m.canMove(x, y, Dir.right)) {
              open++;
              expect(m.canMove(x + 1, y, Dir.left), isTrue);
            }
            if (m.canMove(x, y, Dir.down)) {
              open++;
              expect(m.canMove(x, y + 1, Dir.up), isTrue);
            }
          }
        }
        expect(open, m.n * m.n - 1);
        expect(m.canMove(0, 0, Dir.up) || m.canMove(0, 0, Dir.left), isFalse);
      }
    }
  });

  test('grid: valid, unique and the right number of blanks', () {
    const want = [3, 6, 9, 11];
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds.take(100)) {
        final g = Gen(s).grid(lvl);
        expect(isValidGrid(g.solution, g.n, g.boxes), isTrue);
        expect(countSolutions(g.puzzle, g.n, g.boxes, 2), 1);
        final blanks = g.puzzle.where((v) => v == null).length;
        expect(blanks, inInclusiveRange(want[lvl] - 3, want[lvl]));
        for (var i = 0; i < g.puzzle.length; i++) {
          if (g.puzzle[i] != null) expect(g.puzzle[i], g.solution[i]);
        }
      }
    }
  });

  test('rounds: right length, repeatable, no repeats', () {
    for (final w in World.values) {
      for (final lvl in [0, 1, 2, 3]) {
        final a = makeRound(w, lvl, 42), b = makeRound(w, lvl, 42);
        expect(a.length, kRoundLength[w]);
        expect(a.map(puzzleKey).toList(), b.map(puzzleKey).toList());
        expect(a.map(puzzleKey).toSet().length, a.length);
      }
    }
  });

  test('stars', () {
    expect(starsFor(0), 3);
    expect(starsFor(2), 2);
    expect(starsFor(5), 1);
  });

  test('rewards: stickers, ranks, daily mix and lamps', () {
    expect(kStickers.length, 24);
    expect(kStickers.map((s) => s.emoji).toSet().length, 24);
    expect(rankFor(0).index, 0);
    expect(kMaxStars, 120);
    expect(rankFor(20).index, 1);
    expect(rankFor(108).index, kRanks.length - 1);
    expect(rankFor(108).next, isNull);
    expect(rankFor(5).toNext, 15);
    expect(rankFor(10).progress, closeTo(.5, 1e-9));
    expect(nextSticker([])!.id, 0);
    expect(nextSticker([0, 1])!.id, 2);
    expect(nextSticker(kStickers.map((s) => s.id).toList()), isNull);
    for (final lvl in [0, 1, 2, 3]) {
      final a = makeDaily('2026-12-19', lvl), b = makeDaily('2026-12-19', lvl);
      expect(a.length, 5);
      expect(a.map(puzzleKey).toList(), b.map(puzzleKey).toList());
      expect(a.map((p) => p.runtimeType).toSet().length, 5);
    }
    expect(makeDaily('2026-12-19', 0).map(puzzleKey).toList(), isNot(makeDaily('2026-12-20', 0).map(puzzleKey).toList()));
    expect(weekLamps(['2026-12-19', '2026-12-17'], DateTime(2026, 12, 19)), [false, false, false, false, true, false, true]);
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(dailyLevel(0), 0);
    expect(dailyLevel(12), 1);
    expect(dailyLevel(40), 2);
  });

  test('turn: exactly one option is the same picture', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).turn(lvl);
        final keys = p.options.map(cellsKey).toList();
        expect(keys.toSet().length, keys.length);
        expect(p.options.length, const [3, 4, 4, 5][lvl]);
        final same = lvl == 0 ? [cellsKey(p.target)] : rotations(p.target).map(cellsKey).toList();
        final matches = keys.where(same.contains).toList();
        expect(matches.length, 1);
        expect(keys[p.answer], matches.first);
        if (lvl > 0) expect(keys[p.answer], isNot(cellsKey(p.target)));
        if (lvl >= 2) {
          final mir = allTransforms(p.target).skip(4).map(cellsKey).toList();
          expect(keys.any(mir.contains), isTrue);
        }
        expect(p.target.length, inInclusiveRange(const [3, 4, 5, 5][lvl], const [4, 4, 5, 6][lvl]));
        for (final o in p.options) {
          expect(o.length, p.target.length);
        }
      }
    }
  });

  test('count: the answer is the real count', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).count(lvl);
        final n = p.items.where((t) => t.key == p.target.key).length;
        final want = p.diff ? n - p.items.where((t) => t.key == p.other!.key).length : n;
        expect(p.options[p.answer], want);
        expect(want, greaterThanOrEqualTo(1));
        expect(p.options.toSet().length, p.options.length);
        expect(p.items.length, lessThanOrEqualTo(lvl == 3 ? 16 : 12));
      }
    }
  });

  test('balance: the scales point to one answer', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds) {
        final p = Gen(s).balance(lvl);
        final k = lvl + 2;
        expect(p.items.length, k);
        expect(p.scales.length, k - 1);
        final heavier = {for (var i = 0; i < k; i++) i: <int>{}};
        for (final sc in p.scales) {
          heavier[sc.heavy]!.add(sc.light);
          expect(p.rank[sc.heavy], lessThan(p.rank[sc.light]));
        }
        var changed = true;
        while (changed) {
          changed = false;
          for (final i in heavier.keys) {
            for (final j in List.of(heavier[i]!)) {
              for (final x in heavier[j]!) {
                if (heavier[i]!.add(x)) changed = true;
              }
            }
          }
        }
        final ans = p.options[p.answer];
        if (p.ask == BalanceAsk.lightest) {
          for (var j = 0; j < k; j++) {
            if (j != ans) expect(heavier[j]!.contains(ans), isTrue);
          }
        } else {
          expect(heavier[ans]!.length, k - 1);
        }
      }
    }
  });

  test('sprint: gets harder, combos score more', () {
    expect([0, 3, 4, 8, 12, 40].map(sprintLevel).toList(), [0, 0, 1, 2, 3, 3]);
    expect([1, 2, 3, 5, 9].map(sprintPoints).toList(), [10, 15, 20, 30, 30]);
    final g = Gen(9);
    for (var c = 0; c < 30; c++) {
      final p = makeSprintPuzzle(c, g);
      expect(p is MazePuzzle || p is GridPuzzle, isFalse);
    }
  });

  test('maze hint: following it always reaches the lamp', () {
    for (final lvl in [0, 1, 2, 3]) {
      for (final s in seeds.take(40)) {
        final m = Gen(s).maze(lvl);
        var x = 0, y = 0, steps = 0;
        while (!m.isGoal(x, y)) {
          final d = mazeNextDir(m, x, y)!;
          expect(m.canMove(x, y, d), isTrue);
          x += d.dx;
          y += d.dy;
          steps++;
        }
        expect(steps, solveMaze(m));
      }
    }
  });

  test('kolam: answer mirrors the shown half, the unflipped copy is a trap', () {
    for (var lvl = 0; lvl < kLevels; lvl++) {
      for (final sd in seeds.take(40)) {
        for (final p in makeRound(World.kolam, lvl, sd).cast<KolamPuzzle>()) {
          final want = [...p.shown, for (final c in p.shown) kolamMirror(p.n, p.vertical, c)];
          expect(cellsKey(p.options[p.answer]), cellsKey(want));
          expect(p.options.map(cellsKey).toSet().length, p.options.length);
          expect(p.options.length, lvl < 2 ? 3 : 4);
          final copy = [...p.shown, for (final c in p.shown) p.vertical ? c + p.n ~/ 2 : c + (p.n ~/ 2) * p.n];
          expect(p.options.any((o) => cellsKey(o) == cellsKey(copy)), isTrue);
          for (final o in p.options) {
            final side = kolamShownSide(p.n, p.vertical).toSet();
            expect(cellsKey(o.where(side.contains).toList()), cellsKey(p.shown));
          }
        }
      }
    }
  });

  test('Tamil numerals, festival dates and the weekly summary', () {
    expect(tamilDigits(10), '௧௦');
    expect(tamilDigits(7), '௭');
    expect(festivalFor('auto', DateTime(2027, 1, 15)), Festival.pongal);
    expect(festivalFor('auto', DateTime(2027, 1, 18)), isNull);
    expect(festivalFor('off', DateTime(2027, 1, 15)), isNull);
    expect(festivalFor('deepavali', DateTime(2027, 6, 1)), Festival.deepavali);
    final log = {
      '2026-12-19': DayLog('2026-12-19', rounds: 2, solved: 9, mistakes: 1),
      '2026-12-12': DayLog('2026-12-12', rounds: 5, solved: 20),
      '2026-12-14': DayLog('2026-12-14', rounds: 1, solved: 4),
    };
    final wk = weekSummary(log, DateTime(2026, 12, 19));
    expect(wk.days.length, 7);
    expect(wk.daysPlayed, 2);
    expect(wk.rounds, 3);
    expect(wk.solved, 13);
    expect(DayLog.decode(log['2026-12-19']!.encode())!.solved, 9);
    for (final w in World.values) {
      expect(kSkills[w], isNotNull);
    }
  });
}

/// How hard a puzzle is, roughly: more to look at, more to choose from, bigger steps.
double effort(Puzzle p) => (switch (p) {
      PatternPuzzle q => q.unit.length + q.options.length + q.blank / 10,
      NumberPuzzle q => q.step.abs() + (q.mul ? 6 : 0) + (q.step < 0 ? 2 : 0) + q.options.length,
      OddPuzzle q => q.items.length + (q.group.family == q.odd.family ? 3 : 0),
      SizePuzzle q => q.items.length + (q.ascending ? 0 : 1),
      MazePuzzle q => q.n.toDouble(),
      GridPuzzle q => q.n * 2 + q.puzzle.where((c) => c == null).length + (q.boxes ? 2 : 0),
      TurnPuzzle q => q.target.length + q.options.length + (q.turned ? 1 : 0),
      CountPuzzle q => q.items.length + (q.diff ? 5 : 0),
      BalancePuzzle q => q.items.length * 2 + (q.ask == BalanceAsk.heavier ? 0 : 1),
      KolamPuzzle q => q.n + q.options.length + q.shown.length / 3,
    }).toDouble();

void playRounds(World w, int lvl, int rounds, ChallengeHistory h, List<String> served, {int seed0 = 1}) {
  for (var r = 0; r < rounds; r++) {
    for (final p in makeRound(w, lvl, seed0 + r * 101, history: h)) {
      final id = challengeId(p);
      served.add(id);
      h.add(w, lvl, id);
    }
  }
}

void freshTests() {
  test('fresh: many rounds in a row at one level never repeat a challenge', () {
    for (final w in World.values) {
      for (final lvl in [0, 1, 2, 3]) {
        final h = ChallengeHistory(), served = <String>[];
        // 30 puzzles a world (18 for maze and grid): fewer than the smallest pool
        playRounds(w, lvl, 6, h, served);
        expect(served.toSet().length, served.length, reason: '$w level $lvl');
      }
    }
  });

  test('fresh: every world and level gives 1000 challenges in a row with no repeat', () {
    for (final w in World.values) {
      for (final lvl in [0, 1, 2, 3]) {
        final h = ChallengeHistory(), g = Gen(lvl * 31 + w.index), ids = <String>{};
        for (var i = 0; i < 1000; i++) {
          final id = challengeId(pickFresh(() => g.make(w, lvl), w, lvl, history: h));
          ids.add(id);
          h.add(w, lvl, id);
        }
        expect(ids.length, 1000, reason: '$w level $lvl');
      }
    }
  });

  test('fresh: the memory holds 1000 challenges per world and level', () {
    expect(ChallengeHistory().cap, 1000);
  });

  test('fresh: a round started from a saved memory skips what was played before', () {
    final h = ChallengeHistory();
    final first = makeRound(World.odd, 1, 5, history: h);
    for (final p in first) {
      h.add(World.odd, 1, challengeId(p));
    }
    // same seed: without the memory it would be the very same round
    expect(makeRound(World.odd, 1, 5).map(challengeId).toList(), first.map(challengeId).toList());
    final again = makeRound(World.odd, 1, 5, history: h);
    expect(again.map(challengeId).toSet().intersection(first.map(challengeId).toSet()), isEmpty);
  });

  test('fresh: the memory is per level, so playing easy does not use up hard', () {
    final h = ChallengeHistory();
    for (final p in makeRound(World.pattern, 0, 9)) {
      h.add(World.pattern, 0, challengeId(p));
    }
    expect(h.entries(ChallengeHistory.bucket(World.pattern, 0)).length, 5);
    expect(h.entries(ChallengeHistory.bucket(World.pattern, 1)), isEmpty);
  });

  test('fresh: once every challenge was given, the one given longest ago comes back', () {
    // counting by one up to 10 has only a few dozen challenges
    final g = Gen(3), ids = <String>{};
    for (var i = 0; i < 3000; i++) {
      ids.add(challengeId(g.number(0)));
    }
    expect(ids.length, greaterThan(25)); // more than the old six
    final h = ChallengeHistory();
    for (final id in ids) {
      h.add(World.number, 0, id);
    }
    final g2 = Gen(4);
    final p = pickFresh(() => g2.number(0), World.number, 0, history: h);
    expect(h.age(World.number, 0, challengeId(p)), lessThan(5)); // one of the oldest, not a recent one
  });

  test('fresh: the memory keeps the newest ones and drops the oldest past its size', () {
    final h = ChallengeHistory(cap: 3);
    for (final id in ['a', 'b', 'c', 'd']) {
      h.add(World.maze, 2, id);
    }
    expect(h.entries(ChallengeHistory.bucket(World.maze, 2)), ['b', 'c', 'd']);
    h.add(World.maze, 2, 'b'); // given again: now the newest
    expect(h.entries(ChallengeHistory.bucket(World.maze, 2)), ['c', 'd', 'b']);
    expect(h.age(World.maze, 2, 'a'), -1);
  });

  test('fresh: moving the answer buttons does not make a new challenge', () {
    final p = Gen(11).number(2);
    final moved = NumberPuzzle(
        step: p.step, mul: p.mul, seq: p.seq, blank: p.blank, options: p.options.reversed.toList(), answer: p.options.length - 1 - p.answer);
    expect(challengeId(moved), challengeId(p));
  });

  test('levels: a round mixes the sorts of challenge its level has', () {
    for (final s in seeds.take(30)) {
      expect(makeRound(World.pattern, 1, s).map(kindOf).toSet().length, 3); // ABC, ABB, AABB
      expect(makeRound(World.number, 1, s).map(kindOf).toSet().length, 4); // +2, -1, +1 from 10, +5
      expect(makeRound(World.balance, 2, s).map(kindOf).toSet().length, 2); // heaviest and lightest
    }
  });

  test('levels: each level is harder than the one before', () {
    for (final w in World.values) {
      final avg = <double>[];
      for (final lvl in [0, 1, 2, 3]) {
        final g = Gen(17);
        var sum = 0.0;
        for (var i = 0; i < 300; i++) {
          sum += effort(g.make(w, lvl));
        }
        avg.add(sum / 300);
      }
      for (var l = 1; l < 4; l++) {
        expect(avg[l], greaterThan(avg[l - 1]), reason: '$w level $l: $avg');
      }
    }
  });

  test('numbers, easy: counting on or back by one, or on by tens, the gap anywhere', () {
    final blanks = <int>{}, lengths = <int>{}, steps = <int>{};
    for (final s in seeds) {
      final p = Gen(s).number(0);
      final f = [...p.seq]..[p.blank] = p.options[p.answer];
      expect(const [1, -1, 10], contains(p.step));
      if (p.step == -1) expect(f.every((v) => v! <= 30), isTrue);
      if (p.step == 1) expect(f.every((v) => v! <= 50), isTrue);
      blanks.add(p.blank);
      lengths.add(f.length);
      steps.add(p.step);
    }
    expect(blanks.length, 6);
    expect(lengths, {4, 5, 6});
    expect(steps, {1, -1, 10});
  });
}
