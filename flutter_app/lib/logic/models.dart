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

enum World { pattern, number, odd, size, maze, grid }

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
  const NumberPuzzle({required this.step, required this.seq, required this.blank, required this.options, required this.answer});
  final int step;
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
