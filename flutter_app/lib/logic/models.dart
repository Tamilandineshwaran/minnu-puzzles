/// Data types for the puzzles. Pure Dart, no Flutter imports, so the
/// generators can be unit tested quickly.
library;

class Token {
  const Token(this.shape, this.color);
  final String shape; // one of kShapes ids
  final String color; // one of kColors ids
  String get key => '$shape|$color';
  @override
  bool operator ==(Object other) => other is Token && other.key == key;
  @override
  int get hashCode => key.hashCode;
  @override
  String toString() => key;
}

class Named {
  const Named(this.id, this.en, this.ta);
  final String id, en, ta;
}

class ColorInfo extends Named {
  const ColorInfo(super.id, super.en, super.ta, this.argb);
  final int argb;
}

class Item {
  const Item(this.emoji, this.en, this.ta);
  final String emoji, en, ta;
}

class Category extends Named {
  const Category(super.id, super.en, super.ta, this.family, this.items);
  final String family; // categories in one family overlap (e.g. all animals)
  final List<Item> items;
}

enum World { pattern, number, odd, size, maze, grid, turn, count, balance, kolam }

/// easy, medium, hard, master
const kLevels = 4;

sealed class Puzzle {
  const Puzzle();
}

class PatternPuzzle extends Puzzle {
  const PatternPuzzle({required this.unit, required this.seq, required this.blank, required this.options, required this.answer});
  final String unit;
  final List<Token?> seq; // null = the gap
  final int blank;
  final List<Token> options;
  final int answer; // index into options
}

class NumberPuzzle extends Puzzle {
  const NumberPuzzle({required this.step, required this.seq, required this.blank, required this.options, required this.answer, this.mul = false});
  final int step;
  final bool mul; // true: each number is step times the one before
  final List<int?> seq;
  final int blank;
  final List<int> options;
  final int answer;
}

class OddPuzzle extends Puzzle {
  const OddPuzzle({required this.items, required this.answer, required this.group, required this.odd});
  final List<Item> items;
  final int answer;
  final Category group, odd;
}

class SizePuzzle extends Puzzle {
  const SizePuzzle({required this.token, required this.items, required this.ascending, required this.answer});
  final Token token;
  final List<double> items; // scale of each displayed item
  final bool ascending;
  final List<int> answer; // display indices in tap order
}

/// Wall bits for maze cells.
const int kN = 1, kE = 2, kS = 4, kW = 8;

enum Dir {
  up(0, -1, kN, kS),
  right(1, 0, kE, kW),
  down(0, 1, kS, kN),
  left(-1, 0, kW, kE);

  const Dir(this.dx, this.dy, this.bit, this.opposite);
  final int dx, dy, bit, opposite;
}

class MazePuzzle extends Puzzle {
  const MazePuzzle({required this.n, required this.walls});
  final int n;
  final List<int> walls; // walls[y * n + x], bitmask of kN/kE/kS/kW
  bool canMove(int x, int y, Dir d) {
    final nx = x + d.dx, ny = y + d.dy;
    if (nx < 0 || ny < 0 || nx >= n || ny >= n) return false;
    return walls[y * n + x] & d.bit == 0;
  }

  bool isGoal(int x, int y) => x == n - 1 && y == n - 1;
}

class GridPuzzle extends Puzzle {
  const GridPuzzle({required this.n, required this.boxes, required this.solution, required this.puzzle, required this.symbols});
  final int n;
  final bool boxes; // 2x2 boxes rule (4x4 only)
  final List<int> solution;
  final List<int?> puzzle; // null = empty for the child to fill
  final List<Token> symbols; // symbol index -> picture
}

/// A 3x3 dot picture: which one is the same picture (turned)?
class TurnPuzzle extends Puzzle {
  const TurnPuzzle({required this.target, required this.color, required this.options, required this.answer, required this.turned});
  final List<int> target; // filled cells 0..8
  final String color;
  final List<List<int>> options;
  final int answer;
  final bool turned;
}

/// Something to count: an emoji picture or a coloured shape.
class Thing {
  const Thing.emoji(String this.emoji) : token = null;
  const Thing.token(Token this.token) : emoji = null;
  final String? emoji;
  final Token? token;
  String get key => emoji ?? token!.key;
}

class CountPuzzle extends Puzzle {
  const CountPuzzle({required this.diff, required this.items, required this.target, this.other, required this.options, required this.answer});
  final bool diff; // true: how many more target than other
  final List<Thing> items;
  final Thing target;
  final Thing? other;
  final List<int> options;
  final int answer;
}

class Scale {
  const Scale(this.heavy, this.light, this.heavyLeft);
  final int heavy, light; // item indexes
  final bool heavyLeft;
}

enum BalanceAsk { heavier, heaviest, lightest }

/// Finish the kolam: the shown half is drawn on an n x n dot grid; each option
/// is a whole kolam, and the right one is the mirror image across [vertical] or
/// horizontal centre line.
class KolamPuzzle extends Puzzle {
  const KolamPuzzle({required this.n, required this.vertical, required this.shown, required this.options, required this.answer});
  final int n;
  final bool vertical;
  final List<int> shown; // filled dots on the shown half
  final List<List<int>> options; // whole kolams
  final int answer;
}

class BalancePuzzle extends Puzzle {
  const BalancePuzzle({required this.items, required this.scales, required this.ask, required this.options, required this.answer, required this.rank});
  final List<Token> items;
  final List<Scale> scales;
  final BalanceAsk ask;
  final List<int> options; // item indexes in button order
  final int answer;
  final List<int> rank; // rank[item], 0 = heaviest
}

/// Which world a puzzle belongs to.
World worldOf(Puzzle p) => switch (p) {
      PatternPuzzle() => World.pattern,
      NumberPuzzle() => World.number,
      OddPuzzle() => World.odd,
      SizePuzzle() => World.size,
      MazePuzzle() => World.maze,
      GridPuzzle() => World.grid,
      TurnPuzzle() => World.turn,
      CountPuzzle() => World.count,
      BalancePuzzle() => World.balance,
      KolamPuzzle() => World.kolam,
    };
