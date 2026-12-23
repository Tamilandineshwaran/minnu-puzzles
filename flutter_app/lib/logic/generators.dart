import 'dart:math';

import 'data.dart';
import 'history.dart';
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
    ['ABCDE', 'AABBC', 'ABCAD'],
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
    } else if (level == 3) {
      // master: tokens share shapes and colours, so look closely
      final sh = shuffled(kShapes).take(3).toList(), co = shuffled(kColors).take(3).toList();
      tokens = shuffled([for (final a in sh) for (final b in co) Token(a.id, b.id)]).take(k).toList();
    } else if (r.nextBool()) {
      final s = pick(kShapes).id; // only colour changes
      tokens = shuffled(kColors).take(k).map((c) => Token(s, c.id)).toList();
    } else {
      final c = pick(kColors).id; // only shape changes
      tokens = shuffled(kShapes).take(k).map((s) => Token(s.id, c)).toList();
    }
    final byLetter = {for (var i = 0; i < k; i++) letters[i]: tokens[i]};
    var reps = max(2, (6 / unit.length).ceil());
    if (unit.length * reps > 10) reps = 2;
    final full = <Token>[for (var i = 0; i < reps; i++) for (final ch in unit.split('')) byLetter[ch]!];
    final blank = level < 2 ? full.length - 1 : range(unit.length, full.length - 1);
    final answer = full[blank];
    final nOpts = const [3, 4, 4, 5][level];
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
  /// Sequences of 4 to 6 numbers with one gap anywhere.
  NumberPuzzle number(int level) {
    final len = range(4, 6);
    List<int> run(int start, int step) => [for (var i = 0; i < len; i++) start + i * step];
    NumberPuzzle done(List<int> terms, int step, {bool mul = false}) =>
        _finishNumber(terms, step, mul, r.nextInt(terms.length), level);
    // small numbers first: most starts are low, some go higher
    int low(int small, int big) => r.nextDouble() < .6 ? range(0, small) : range(0, big);
    switch (level) {
      case 0:
        // counting on by one within 50, back by one within 30, on by tens within 100
        final k = r.nextDouble();
        if (k < .55) return done(run(low(10, 51 - len), 1), 1);
        if (k < .8) return done(run(len - 1 + low(12, 31 - len), -1), -1);
        return done(run(10 * range(0, 11 - len), 10), 10);
      case 1:
        switch (r.nextInt(4)) {
          case 0:
            return done(run(low(10, 30), 2), 2);
          case 1:
            return done(run(len - 1 + range(5, 45), -1), -1);
          case 2:
            return done(run(range(10, 80), 1), 1);
          default:
            return done(run(5 * range(0, 10), 5), 5); // counting in fives
        }
      case 2:
        final step = pick(const [3, 4, 5, 10, -2, -5]);
        final start = step > 0
            ? (step == 10 ? range(1, 50) : range(1, 40))
            : range(-step * (len - 1) + 1, -step * (len - 1) + 40);
        return done(run(start, step), step);
      default:
        if (r.nextDouble() < .35) {
          // master: doubling
          final st = range(1, 6);
          return done([for (var i = 0; i < len; i++) st << i], 2, mul: true);
        }
        final step = pick(const [6, 7, 8, 9, 11, 12, 15, -3, -4, -6, -7]);
        final start = step > 0 ? range(1, 40) : range(-step * (len - 1) + 1, -step * (len - 1) + 40);
        return done(run(start, step), step);
    }
  }

  NumberPuzzle _finishNumber(List<int> terms, int step, bool mul, int blank, int level) {
    final ans = terms[blank];
    final n = level == 0 ? 3 : 4;
    final opts = <int>[ans];
    final cands = mul
        ? [ans + 1, ans - 1, ans + 2, ans * 2, ans ~/ 2 + 1, ans + terms[0]]
        : [ans + 1, ans - 1, ans + step, ans - step, ans + 2, ans - 2, ans + 10, ans - 10];
    for (final c in shuffled(cands)) {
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
      mul: mul,
      step: step,
      seq: [for (var i = 0; i < terms.length; i++) i == blank ? null : terms[i]],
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
          .where((c) => c.id != group.id && (level >= 2 ? c.family == group.family : c.family != group.family))
          .toList();
      if (others.isEmpty) continue; // no sibling category at hard level
      final oddCat = pick(others);
      final members = shuffled(group.items).take(const [3, 4, 4, 5][level]).toList();
      final oddItem = pick(oddCat.items);
      final items = shuffled([...members, oddItem]);
      return OddPuzzle(items: items, answer: items.indexOf(oddItem), group: group, odd: oddCat);
    }
  }

  // ---------- 4. size order ----------
  /// Size steps for each level. Each set keeps clear gaps for its level.
  static const sizeSets = [
    [
      [0.35, 0.65, 1.0],
      [0.3, 0.6, 0.95],
      [0.4, 0.7, 1.0],
      [0.3, 0.55, 0.85],
    ],
    [
      [0.3, 0.5, 0.75, 1.0],
      [0.25, 0.45, 0.7, 0.95],
    ],
    [
      [0.3, 0.45, 0.6, 0.8, 1.0],
    ],
    [
      [0.25, 0.38, 0.5, 0.63, 0.8, 1.0],
    ],
  ];

  SizePuzzle size(int level) {
    final sizes = pick(sizeSets[level]);
    final token = Token(pick(kShapes).id, pick(kColors).id);
    // easy levels mostly go small to big, now and then big to small
    final ascending = level < 2 ? r.nextDouble() < .7 : r.nextBool();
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
  static const mazeSizes = [4, 5, 7, 9];

  MazePuzzle maze(int level, {int? size}) {
    final n = size ?? mazeSizes[level];
    if (level == 0 && r.nextBool()) return _primMaze(n);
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

  /// A maze grown from random edges of the cells reached so far (Prim's way):
  /// many short side paths, a different feel from the long winding ones.
  MazePuzzle _primMaze(int n) {
    final walls = List.filled(n * n, kN | kE | kS | kW);
    final inMaze = List.filled(n * n, false);
    final edges = <(int, int, Dir)>[];
    void addCell(int x, int y) {
      inMaze[y * n + x] = true;
      for (final d in Dir.values) {
        final nx = x + d.dx, ny = y + d.dy;
        if (nx >= 0 && ny >= 0 && nx < n && ny < n && !inMaze[ny * n + nx]) edges.add((x, y, d));
      }
    }

    addCell(0, 0);
    while (edges.isNotEmpty) {
      final (x, y, d) = edges.removeAt(r.nextInt(edges.length));
      final nx = x + d.dx, ny = y + d.dy;
      if (inMaze[ny * n + nx]) continue;
      walls[y * n + x] &= ~d.bit;
      walls[ny * n + nx] &= ~d.opposite;
      addCell(nx, ny);
    }
    return MazePuzzle(n: n, walls: walls);
  }

  // ---------- 6. grid (mini sudoku with shapes) ----------
  static const gridCfg = [(3, false, 3), (4, false, 6), (4, true, 9), (4, true, 11)];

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

  // ---------- 7. turn the picture ----------
  TurnPuzzle turn(int level) {
    // dots in the picture: easy 3 or 4, master 5 or 6
    final k = switch (level) { 0 => range(3, 4), 1 => 4, 2 => 5, _ => range(5, 6) };
    List<int> randomCells() => (shuffled(List.generate(9, (i) => i)).take(k).toList()..sort());
    late List<int> target;
    do {
      target = randomCells();
      // easy shows the picture unturned, so even a balanced picture works;
      // turned levels need a picture that looks different every way round
    } while (level > 0 && allTransforms(target).map(cellsKey).toSet().length != 8);
    final answer = level == 0 ? target : rotations(target)[range(1, 3)];
    final banned = allTransforms(target).map(cellsKey).toSet();
    final opts = <List<int>>[answer];
    if (level >= 2) opts.add(rotations(mirrorCells(target))[range(0, 3)]); // the mirror trap
    var guard = 0;
    while (opts.length < const [3, 4, 4, 5][level] && guard++ < 500) {
      final c = randomCells();
      final key = cellsKey(c);
      if (banned.contains(key) || opts.any((o) => cellsKey(o) == key)) continue;
      opts.add(c);
    }
    final options = shuffled(opts);
    return TurnPuzzle(
      target: target,
      color: pick(kColors).id,
      options: options,
      answer: options.indexWhere((o) => cellsKey(o) == cellsKey(answer)),
      turned: level > 0,
    );
  }

  // ---------- 8. count ----------
  List<int> _numberOptions(int ans, int n, int min) {
    final opts = <int>[ans];
    for (final c in shuffled([ans + 1, ans - 1, ans + 2, ans - 2, ans + 3])) {
      if (opts.length >= n) break;
      if (c >= min && !opts.contains(c)) opts.add(c);
    }
    var x = ans + 4;
    while (opts.length < n) {
      if (!opts.contains(x)) opts.add(x);
      x++;
    }
    return shuffled(opts);
  }

  CountPuzzle count(int level) {
    if (level == 0) {
      // one kind of thing, 2 to 12 of them: a picture or a coloured shape
      final t = r.nextInt(3) == 0
          ? Thing.token(Token(pick(kShapes).id, pick(kColors).id))
          : Thing.emoji(pick(pick(kCategories).items).emoji);
      final n = r.nextDouble() < .6 ? range(2, 6) : range(2, 12);
      final options = _numberOptions(n, 3, 1);
      return CountPuzzle(diff: false, items: List.filled(n, t), target: t, options: options, answer: options.indexOf(n));
    }
    if (level == 1) {
      final target = Token(pick(kShapes).id, pick(kColors).id);
      final n = range(3, 8), total = range(max(9, n + 3), 12);
      final items = <Thing>[for (var i = 0; i < n; i++) Thing.token(target)];
      while (items.length < total) {
        final t = r.nextBool() ? Token(target.shape, pick(kColors).id) : Token(pick(kShapes).id, target.color);
        if (t != target) items.add(Thing.token(t));
      }
      final options = _numberOptions(n, 4, 1);
      return CountPuzzle(diff: false, items: shuffled(items), target: Thing.token(target), options: options, answer: options.indexOf(n));
    }
    final shapes = shuffled(kShapes), colors = shuffled(kColors);
    final a = Token(shapes[0].id, colors[0].id), b = Token(shapes[1].id, colors[1].id);
    final cap = level == 3 ? 16 : 12;
    final na = level == 3 ? range(6, 10) : range(4, 8);
    final nb = range(1, min(na - 1, cap - na));
    final extra = level == 3 ? min(3, cap - na - nb) : 0; // look-alikes: a's shape in b's colour
    final items = shuffled(<Thing>[
      for (var i = 0; i < na; i++) Thing.token(a),
      for (var i = 0; i < nb; i++) Thing.token(b),
      for (var i = 0; i < extra; i++) Thing.token(Token(a.shape, b.color)),
    ]);
    final options = _numberOptions(na - nb, 4, 0);
    return CountPuzzle(
        diff: true, items: items, target: Thing.token(a), other: Thing.token(b), options: options, answer: options.indexOf(na - nb));
  }

  // ---------- 9. balance scale ----------
  BalancePuzzle balance(int level) {
    final k = level + 2;
    final shapes = shuffled(kShapes), colors = shuffled(kColors);
    final items = [for (var i = 0; i < k; i++) Token(shapes[i].id, colors[i].id)];
    final rank = shuffled(List.generate(k, (i) => i)); // rank[item], 0 = heaviest
    final byRank = List.generate(k, (i) => i)..sort((x, y) => rank[x] - rank[y]);
    final scales = shuffled([for (var i = 0; i + 1 < k; i++) Scale(byRank[i], byRank[i + 1], r.nextBool())]);
    final ask = level == 0
        ? BalanceAsk.heavier
        : level == 1
            ? BalanceAsk.heaviest
            : (r.nextBool() ? BalanceAsk.heaviest : BalanceAsk.lightest);
    final ansItem = ask == BalanceAsk.lightest ? byRank.last : byRank.first;
    final options = shuffled(List.generate(k, (i) => i));
    return BalancePuzzle(items: items, scales: scales, ask: ask, options: options, answer: options.indexOf(ansItem), rank: rank);
  }

  /// Kolam: the answer mirrors the shown half. Traps: the half copied without
  /// flipping, and (from medium) a mirror with one petal wrong.
  KolamPuzzle kolam(int level) {
    // easy and medium use the small 4x4 board or a 6x6 board with few dots
    final big = r.nextBool();
    final cfg = [
      big ? (n: 6, both: false, lo: 3, hi: 4, opts: 3, near: 0) : (n: 4, both: false, lo: 3, hi: 4, opts: 3, near: 0),
      big ? (n: 6, both: true, lo: 4, hi: 5, opts: 3, near: 1) : (n: 4, both: true, lo: 4, hi: 5, opts: 3, near: 1),
      (n: 6, both: true, lo: 6, hi: 8, opts: 4, near: 1),
      (n: 6, both: true, lo: 7, hi: 9, opts: 4, near: 2),
    ];
    final c = cfg[level], n = c.n;
    final vertical = c.both ? r.nextBool() : true;
    final side = kolamShownSide(n, vertical);
    final hidden = [for (final x in side) kolamMirror(n, vertical, x)];
    while (true) {
      final shown = shuffled(side).take(range(c.lo, c.hi)).toList()..sort();
      final mirror = [for (final x in shown) kolamMirror(n, vertical, x)];
      final copy = [for (final x in shown) vertical ? x + n ~/ 2 : x + (n ~/ 2) * n];
      if (cellsKey(mirror) == cellsKey(copy)) continue; // the copy trap must look different
      final wrongs = <List<int>>[copy];
      for (var k = 0; k < c.near; k++) {
        final flip = pick(hidden);
        final m = mirror.toSet();
        if (!m.remove(flip)) m.add(flip);
        wrongs.add(m.toList());
      }
      while (wrongs.length < c.opts - 1) {
        wrongs.add(shuffled(hidden).take(range(2, max(2, shown.length))).toList());
      }
      final halves = [mirror, ...wrongs];
      if (halves.map(cellsKey).toSet().length != halves.length) continue;
      final order = shuffled(List.generate(halves.length, (i) => i));
      return KolamPuzzle(
        n: n,
        vertical: vertical,
        shown: shown,
        options: [for (final i in order) ([...shown, ...halves[i]]..sort())],
        answer: order.indexOf(0),
      );
    }
  }

  Puzzle make(World w, int level) => switch (w) {
        World.kolam => kolam(level),
        World.turn => turn(level),
        World.count => count(level),
        World.balance => balance(level),
        World.pattern => pattern(level),
        World.number => number(level),
        World.odd => odd(level),
        World.size => size(level),
        World.maze => maze(level),
        World.grid => grid(level),
      };
}

// ---------- helpers shared with tests ----------
List<int> rot90(List<int> cells) => (cells.map((i) => (i % 3) * 3 + (2 - i ~/ 3)).toList()..sort());
List<int> mirrorCells(List<int> cells) => (cells.map((i) => (i ~/ 3) * 3 + (2 - i % 3)).toList()..sort());
String cellsKey(List<int> cells) => (List.of(cells)..sort()).join(',');
int kolamMirror(int n, bool vertical, int c) {
  final x = c % n, y = c ~/ n;
  return vertical ? y * n + (n - 1 - x) : (n - 1 - y) * n + x;
}

List<int> kolamShownSide(int n, bool vertical) => [
      for (var c = 0; c < n * n; c++)
        if ((vertical ? c % n : c ~/ n) < n ~/ 2) c,
    ];
List<List<int>> rotations(List<int> cells) {
  final out = [List.of(cells)..sort()];
  for (var i = 0; i < 3; i++) {
    out.add(rot90(out.last));
  }
  return out;
}

List<List<int>> allTransforms(List<int> cells) => [...rotations(cells), ...rotations(mirrorCells(cells))];

// ---------- Brain Sprint ----------
const kSprintSeconds = 60;
const kSprintWorlds = [World.pattern, World.number, World.odd, World.size, World.turn, World.count, World.balance, World.kolam];
int sprintLevel(int correct) => min(3, correct ~/ 4);
/// The next Brain Sprint puzzle. With a [history], skips challenges already given.
Puzzle makeSprintPuzzle(int correct, Gen g, {ChallengeHistory? history, Set<String>? used}) {
  final w = g.pick(kSprintWorlds), level = sprintLevel(correct);
  return pickFresh(() => g.make(w, level), w, level, history: history, used: used);
}
int sprintPoints(int combo) => 10 + 5 * min(combo - 1, 4);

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

/// First step on the shortest way from (x, y) to the lamp, for hints.
Dir? mazeNextDir(MazePuzzle m, int x, int y) {
  final n = m.n;
  final prev = <int, (int, Dir)?>{y * n + x: null};
  final q = <(int, int)>[(x, y)];
  var head = 0;
  while (head < q.length) {
    final (cx, cy) = q[head++];
    for (final d in Dir.values) {
      if (!m.canMove(cx, cy, d)) continue;
      final k = (cy + d.dy) * n + cx + d.dx;
      if (!prev.containsKey(k)) {
        prev[k] = (cy * n + cx, d);
        q.add((cx + d.dx, cy + d.dy));
      }
    }
  }
  var k = n * n - 1;
  Dir? first;
  while (prev[k] != null) {
    final (pk, d) = prev[k]!;
    first = d;
    k = pk;
  }
  return first;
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

/// A round of puzzles for one world and level. Same seed and same memory, same round.
/// With a [history], challenges the child was already given at this world and
/// level are skipped; [avoid] lists fingerprints that must not come again either
/// (for example the puzzles already played in this round).
List<Puzzle> makeRound(World w, int level, int seed, {ChallengeHistory? history, Iterable<String> avoid = const []}) {
  final g = Gen(seed);
  final out = <Puzzle>[];
  final used = <String>{...avoid};
  final kinds = <String>{};
  while (out.length < kRoundLength[w]!) {
    out.add(pickFresh(() => g.make(w, level), w, level, history: history, used: used, kinds: kinds));
  }
  return out;
}

/// Draws challenges from [make] until it finds one the child has not been
/// given (and, where it can, of a kind not yet in this round). When every draw
/// was given before, it serves the one given longest ago, so a small set of
/// challenges comes round in turn instead of the same few again and again.
/// Adds the chosen one to [used] and its kind to [kinds].
Puzzle pickFresh(
  Puzzle Function() make,
  World w,
  int level, {
  ChallengeHistory? history,
  Set<String>? used,
  Set<String>? kinds,
  int tries = 120,
}) {
  used ??= <String>{};
  kinds ??= <String>{};
  Puzzle? best;
  String? bestId;
  var bestScore = -1;
  for (var i = 0; i < tries; i++) {
    final p = make();
    final id = challengeId(p);
    final kind = kindOf(p);
    final newKind = kind.isEmpty || !kinds.contains(kind);
    final age = history?.age(w, level, id) ?? -1;
    // never twice in one round; fresh beats seen; seen longest ago beats seen lately
    final score = used.contains(id) ? 0 : (age < 0 ? 4000 : 1000 - age) * 2 + (newKind ? 1 : 0);
    if (score > bestScore) {
      best = p;
      bestId = id;
      bestScore = score;
    }
    if (age < 0 && newKind && !used.contains(id)) break;
  }
  used.add(bestId!);
  final k = kindOf(best!);
  if (k.isNotEmpty) kinds.add(k);
  return best;
}

/// What the child sees in a challenge, leaving out the order of the answer
/// buttons, so the same question with its buttons moved counts as a repeat.
String challengeKey(Puzzle p) {
  String sortedJoin(Iterable<Object> xs) => (xs.map((x) => '$x').toList()..sort()).join(',');
  return switch (p) {
    PatternPuzzle q => 'p${q.seq}',
    NumberPuzzle q => 'n${q.seq}',
    OddPuzzle q => 'o${sortedJoin(q.items.map((i) => i.emoji))}',
    SizePuzzle q => 's${q.token}${q.items}${q.ascending}',
    MazePuzzle q => 'm${q.n}${q.walls}',
    GridPuzzle q => 'g${q.puzzle}${q.symbols}',
    TurnPuzzle q => 't${q.target}${q.color}${q.options[q.answer]}',
    CountPuzzle q => q.diff
        ? 'c${q.target.key}${q.other!.key}${q.items.map((t) => t.key)}'
        : (q.items.map((t) => t.key).toSet().length == 1 ? 'c${q.target.key}x${q.items.length}' : 'c${q.target.key}${q.items.map((t) => t.key)}'),
    BalancePuzzle q => 'b${q.items}${q.rank}${q.ask}',
    KolamPuzzle q => 'k${q.n}${q.vertical}${q.shown}',
  };
}

/// Short fingerprint of [challengeKey], the form kept in the child's history.
String challengeId(Puzzle p) => fingerprint(challengeKey(p));

/// The sort of challenge, so a round mixes them: the pattern's repeating unit,
/// the number step, the odd-one-out group, what the scale asks, and so on.
/// Empty where a world has only one sort.
String kindOf(Puzzle p) => switch (p) {
      PatternPuzzle q => q.unit,
      NumberPuzzle q => '${q.mul ? 'x' : ''}${q.step}',
      OddPuzzle q => q.group.id,
      SizePuzzle q => '${q.ascending}',
      CountPuzzle q => q.diff ? 'diff' : q.target.key,
      BalancePuzzle q => q.ask.name,
      KolamPuzzle q => q.vertical ? 'v' : 'h',
      MazePuzzle() || GridPuzzle() || TurnPuzzle() => '',
    };

String puzzleKey(Puzzle p) => switch (p) {
      PatternPuzzle q => 'p${q.seq}${q.options}',
      NumberPuzzle q => 'n${q.seq}${q.options}',
      OddPuzzle q => 'o${q.items.map((i) => i.emoji).join()}',
      SizePuzzle q => 's${q.token}${q.items}${q.ascending}',
      MazePuzzle q => 'm${q.walls}',
      GridPuzzle q => 'g${q.puzzle}${q.symbols}',
      TurnPuzzle q => 't${q.target}${q.options}',
      CountPuzzle q => 'c${q.items.map((t) => t.key)}${q.options}',
      BalancePuzzle q => 'b${q.items}${q.rank}${q.ask}',
      KolamPuzzle q => 'k${q.vertical}${q.shown}${q.options}',
    };

int starsFor(int mistakes) => mistakes == 0 ? 3 : (mistakes <= 2 ? 2 : 1);
