import 'dart:math';

import 'data.dart';
import 'models.dart';

/// Puzzle generators. Same rules as the web prototype (web/logic.js).
/// Levels: 0 = easy (ages 5-6), 1 = medium (6-7), 2 = hard (8-9).
class Gen {
  Gen(int seed) : r = Random(seed);
  final Random r;

  T pick<T>(List<T> xs) => xs[r.nextInt(xs.length)];
  int range(int lo, int hi) => lo + r.nextInt(hi - lo + 1);
  List<T> shuffled<T>(Iterable<T> xs) => xs.toList()..shuffle(r);

  // ---------- 1. patterns ----------
  static const units = [
    ['AB', 'AAB'],
    ['ABC', 'ABB', 'AABB'],
    ['ABCD', 'ABBC', 'ABAC'],
  ];

  PatternPuzzle pattern(int level) {
    final unit = pick(units[level]);
    final letters = unit.split('').toSet().toList();
    final k = letters.length;
    late List<Token> tokens;
    if (level < 2) {
      final shapes = shuffled(kShapes).take(k).toList();
      final colors = shuffled(kColors).take(k).toList();
      tokens = [for (var i = 0; i < k; i++) Token(shapes[i].id, colors[i].id)];
    } else if (r.nextBool()) {
      final s = pick(kShapes).id; // only colour changes
      tokens = shuffled(kColors).take(k).map((c) => Token(s, c.id)).toList();
    } else {
      final c = pick(kColors).id; // only shape changes
      tokens = shuffled(kShapes).take(k).map((s) => Token(s.id, c)).toList();
    }
    final byLetter = {for (var i = 0; i < k; i++) letters[i]: tokens[i]};
    var reps = max(2, (6 / unit.length).ceil());
    if (unit.length * reps > 9) reps = 2;
    final full = <Token>[for (var i = 0; i < reps; i++) for (final ch in unit.split('')) byLetter[ch]!];
    final blank = level < 2 ? full.length - 1 : range(unit.length, full.length - 1);
    final answer = full[blank];
    final nOpts = level == 0 ? 3 : 4;
    final opts = <Token>[answer, ...shuffled(tokens.where((t) => t != answer))];
    final sameShape = tokens.every((t) => t.shape == tokens.first.shape);
    var guard = 0;
    while (opts.length < nOpts && guard++ < 200) {
      final t = level == 2
          ? (sameShape ? Token(tokens.first.shape, pick(kColors).id) : Token(pick(kShapes).id, tokens.first.color))
          : Token(pick(kShapes).id, pick(kColors).id);
      if (!opts.contains(t)) opts.add(t);
    }
    final options = shuffled(opts.take(nOpts));
    return PatternPuzzle(
      unit: unit,
      seq: [for (var i = 0; i < full.length; i++) i == blank ? null : full[i]],
      blank: blank,
      options: options,
      answer: options.indexOf(answer),
    );
  }

  // ---------- 2. number sequences ----------
  NumberPuzzle number(int level) {
    late int start, step;
    if (level == 0) {
      step = 1;
      start = range(1, 6);
    } else if (level == 1) {
      switch (r.nextInt(3)) {
        case 0:
          step = 2;
          start = range(1, 10);
        case 1:
          step = -1;
          start = range(8, 20);
        default:
          step = 1;
          start = range(10, 15);
      }
    } else {
      step = pick(const [3, 4, 5, 10, -2, -5]);
      if (step > 0) {
        start = step == 10 ? range(10, 50) : range(1, 30);
      } else {
        start = range(-step * 4 + 1, -step * 4 + 30);
      }
    }
    final terms = [for (var i = 0; i < 5; i++) start + i * step];
    final blank = level == 0 ? 4 : r.nextInt(5);
    final ans = terms[blank];
    final n = level == 0 ? 3 : 4;
    final opts = <int>[ans];
    for (final c in shuffled([ans + 1, ans - 1, ans + step, ans - step, ans + 2, ans - 2, ans + 10, ans - 10])) {
      if (opts.length >= n) break;
      if (c >= 0 && !opts.contains(c) && !terms.contains(c)) opts.add(c);
    }
    var extra = 1;
    while (opts.length < n) {
      final c = ans + extra * 3;
      if (!opts.contains(c) && !terms.contains(c)) opts.add(c);
      extra++;
    }
    final options = shuffled(opts);
    return NumberPuzzle(
      step: step,
      seq: [for (var i = 0; i < 5; i++) i == blank ? null : terms[i]],
      blank: blank,
      options: options,
      answer: options.indexOf(ans),
    );
  }

  // ---------- 3. odd one out ----------
  OddPuzzle odd(int level) {
    while (true) {
      final group = pick(kCategories);
      final others = kCategories
          .where((c) => c.id != group.id && (level == 2 ? c.family == group.family : c.family != group.family))
          .toList();
      if (others.isEmpty) continue; // no sibling category at hard level
      final oddCat = pick(others);
      final members = shuffled(group.items).take(level == 0 ? 3 : 4).toList();
      final oddItem = pick(oddCat.items);
      final items = shuffled([...members, oddItem]);
      return OddPuzzle(items: items, answer: items.indexOf(oddItem), group: group, odd: oddCat);
    }
  }

  // ---------- 4. size order ----------
  static const sizeSets = [
    [0.35, 0.65, 1.0],
    [0.3, 0.5, 0.75, 1.0],
    [0.3, 0.45, 0.6, 0.8, 1.0],
  ];

  SizePuzzle size(int level) {
    final sizes = sizeSets[level];
    final token = Token(pick(kShapes).id, pick(kColors).id);
    final ascending = level < 2 ? true : r.nextBool();
    List<int> order;
    bool sortedEither(List<int> o) {
      var up = true, down = true;
      for (var i = 0; i < o.length; i++) {
        if (o[i] != i) up = false;
        if (o[i] != o.length - 1 - i) down = false;
      }
      return up || down;
    }

    do {
      order = shuffled(List.generate(sizes.length, (i) => i));
    } while (sortedEither(order));
    final items = [for (final i in order) sizes[i]];
    final idx = List.generate(items.length, (i) => i)
      ..sort((a, b) => ascending ? items[a].compareTo(items[b]) : items[b].compareTo(items[a]));
    return SizePuzzle(token: token, items: items, ascending: ascending, answer: idx);
  }

  // ---------- 5. maze ----------
  static const mazeSizes = [4, 5, 7];

  MazePuzzle maze(int level, {int? size}) {
    final n = size ?? mazeSizes[level];
    final walls = List.filled(n * n, kN | kE | kS | kW);
    final seen = List.filled(n * n, false);
    final stack = <(int, int)>[(0, 0)];
    seen[0] = true;
    while (stack.isNotEmpty) {
      final (x, y) = stack.last;
      final nbrs = Dir.values.where((d) {
        final nx = x + d.dx, ny = y + d.dy;
        return nx >= 0 && ny >= 0 && nx < n && ny < n && !seen[ny * n + nx];
      }).toList();
      if (nbrs.isEmpty) {
        stack.removeLast();
        continue;
      }
      final d = pick(nbrs);
      final nx = x + d.dx, ny = y + d.dy;
      walls[y * n + x] &= ~d.bit;
      walls[ny * n + nx] &= ~d.opposite;
      seen[ny * n + nx] = true;
      stack.add((nx, ny));
    }
    return MazePuzzle(n: n, walls: walls);
  }

  // ---------- 6. grid (mini sudoku with shapes) ----------
  static const gridCfg = [(3, false, 3), (4, false, 6), (4, true, 9)];

  GridPuzzle grid(int level) {
    final (n, boxes, blanks) = gridCfg[level];
    final List<List<int>> base = boxes
        ? const [
            [0, 1, 2, 3],
            [2, 3, 0, 1],
            [1, 0, 3, 2],
            [3, 2, 1, 0],
          ]
        : List.generate(n, (y) => List.generate(n, (x) => (x + y) % n));
    List<int> perm() {
      if (!boxes) return shuffled(List.generate(n, (i) => i));
      return [for (final b in shuffled([0, 1])) ...shuffled([b * 2, b * 2 + 1])];
    }

    final rows = perm(), cols = perm();
    final sym = shuffled(List.generate(n, (i) => i));
    final solution = [for (var y = 0; y < n; y++) for (var x = 0; x < n; x++) sym[base[rows[y]][cols[x]]]];
    final puzzle = List<int?>.from(solution);
    var removed = 0;
    for (final idx in shuffled(List.generate(n * n, (i) => i))) {
      if (removed >= blanks) break;
      final keep = puzzle[idx];
      puzzle[idx] = null;
      if (countSolutions(puzzle, n, boxes, 2) == 1) {
        removed++;
      } else {
        puzzle[idx] = keep;
      }
    }
    final shapes = shuffled(kShapes).take(n).toList();
    final colors = shuffled(kColors).take(n).toList();
    return GridPuzzle(
      n: n,
      boxes: boxes,
      solution: solution,
      puzzle: puzzle,
      symbols: [for (var i = 0; i < n; i++) Token(shapes[i].id, colors[i].id)],
    );
  }

  Puzzle make(World w, int level) => switch (w) {
        World.pattern => pattern(level),
        World.number => number(level),
        World.odd => odd(level),
        World.size => size(level),
        World.maze => maze(level),
        World.grid => grid(level),
      };
}

// ---------- helpers shared with tests ----------
bool fits(List<int?> g, int n, bool boxes, int idx, int v) {
  final x = idx % n, y = idx ~/ n;
  for (var i = 0; i < n; i++) {
    if (g[y * n + i] == v || g[i * n + x] == v) return false;
  }
  if (boxes) {
    final bx = x - x % 2, by = y - y % 2;
    for (var dy = 0; dy < 2; dy++) {
      for (var dx = 0; dx < 2; dx++) {
        if (g[(by + dy) * n + bx + dx] == v) return false;
      }
    }
  }
  return true;
}

int countSolutions(List<int?> puzzle, int n, bool boxes, int limit) {
  final g = List<int?>.from(puzzle);
  var count = 0;
  void go() {
    if (count >= limit) return;
    final idx = g.indexOf(null);
    if (idx < 0) {
      count++;
      return;
    }
    for (var v = 0; v < n; v++) {
      if (fits(g, n, boxes, idx, v)) {
        g[idx] = v;
        go();
        g[idx] = null;
        if (count >= limit) return;
      }
    }
  }

  go();
  return count;
}

bool isValidGrid(List<int> g, int n, bool boxes) {
  for (var i = 0; i < n; i++) {
    final row = <int>{}, col = <int>{};
    for (var j = 0; j < n; j++) {
      row.add(g[i * n + j]);
      col.add(g[j * n + i]);
    }
    if (row.length != n || col.length != n) return false;
  }
  if (boxes) {
    for (var b = 0; b < 4; b++) {
      final bx = (b % 2) * 2, by = (b ~/ 2) * 2, s = <int>{};
      for (var dy = 0; dy < 2; dy++) {
        for (var dx = 0; dx < 2; dx++) {
          s.add(g[(by + dy) * n + bx + dx]);
        }
      }
      if (s.length != 4) return false;
    }
  }
  return true;
}

/// Shortest path length from start to goal, or -1.
int solveMaze(MazePuzzle m) {
  final n = m.n;
  final dist = List.filled(n * n, -1);
  dist[0] = 0;
  final q = <(int, int)>[(0, 0)];
  var head = 0;
  while (head < q.length) {
    final (x, y) = q[head++];
    for (final d in Dir.values) {
      if (!m.canMove(x, y, d)) continue;
      final nx = x + d.dx, ny = y + d.dy;
      if (dist[ny * n + nx] < 0) {
        dist[ny * n + nx] = dist[y * n + x] + 1;
        q.add((nx, ny));
      }
    }
  }
  return dist[n * n - 1];
}

/// A round of puzzles for one world and level. Same seed, same round.
List<Puzzle> makeRound(World w, int level, int seed) {
  final g = Gen(seed);
  final out = <Puzzle>[];
  final seen = <String>{};
  var guard = 0;
  while (out.length < kRoundLength[w]! && guard++ < 100) {
    final p = g.make(w, level);
    final key = puzzleKey(p);
    if (!seen.add(key)) continue; // no repeats within a round
    out.add(p);
  }
  return out;
}

String puzzleKey(Puzzle p) => switch (p) {
      PatternPuzzle q => 'p${q.seq}${q.options}',
      NumberPuzzle q => 'n${q.seq}${q.options}',
      OddPuzzle q => 'o${q.items.map((i) => i.emoji).join()}',
      SizePuzzle q => 's${q.token}${q.items}${q.ascending}',
      MazePuzzle q => 'm${q.walls}',
      GridPuzzle q => 'g${q.puzzle}${q.symbols}',
    };

int starsFor(int mistakes) => mistakes == 0 ? 3 : (mistakes <= 2 ? 2 : 1);
