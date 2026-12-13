import '../../core/engine.dart';

/// Cell values: 0 empty, 1 bulb, 2 dot ("no bulb here").
class AkariState {
  const AkariState(this.w, this.h, this.grid, this.cells);
  final int w;
  final int h;

  /// One character per cell: '.' floor, '#' blank post, '0'..'4' numbered post.
  final String grid;
  final List<int> cells;

  bool floor(int i) => grid[i] == '.';

  List<int> beside(int i) => [
    if (i % w > 0) i - 1,
    if (i % w < w - 1) i + 1,
    if (i >= w) i - w,
    if (i < w * (h - 1)) i + w,
  ];

  /// Floor cells a bulb at [i] would light, not counting [i].
  Iterable<int> sight(int i) sync* {
    for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      var x = i % w + dx, y = i ~/ w + dy;
      while (x >= 0 && y >= 0 && x < w && y < h && floor(y * w + x)) {
        yield y * w + x;
        x += dx;
        y += dy;
      }
    }
  }

  Set<int> get lit => {
    for (var i = 0; i < cells.length; i++)
      if (cells[i] == 1) ...[i, ...sight(i)],
  };

  /// Bulbs that see each other or crowd a numbered post.
  Set<int> get conflicts {
    final bad = <int>{};
    for (var i = 0; i < cells.length; i++) {
      if (cells[i] == 1 && sight(i).any((j) => cells[j] == 1)) bad.add(i);
      final need = int.tryParse(grid[i]);
      if (need != null) {
        final bulbs = beside(i).where((j) => cells[j] == 1).toList();
        if (bulbs.length > need) bad.addAll(bulbs);
      }
    }
    return bad;
  }
}

typedef AkariMove = ({int cell, int value});

class AkariEngine extends PuzzleEngine<AkariState, AkariMove> {
  const AkariEngine();

  @override
  AkariState load(Map<String, dynamic> data) {
    final rows = (data['grid'] as List).cast<String>();
    return AkariState(
      rows.first.length,
      rows.length,
      rows.join(),
      List.filled(rows.first.length * rows.length, 0),
    );
  }

  @override
  List<AkariMove> legalMoves(AkariState s) => [
    for (var i = 0; i < s.cells.length; i++)
      if (s.floor(i))
        for (var v = 0; v <= 2; v++)
          if (s.cells[i] != v) (cell: i, value: v),
  ];

  @override
  AkariState? apply(AkariState s, AkariMove m) {
    if (m.cell < 0 || m.cell >= s.cells.length || m.value < 0 || m.value > 2)
      return null;
    if (!s.floor(m.cell) || s.cells[m.cell] == m.value) return null;
    return AkariState(
      s.w,
      s.h,
      s.grid,
      List.unmodifiable(List.of(s.cells)..[m.cell] = m.value),
    );
  }

  @override
  bool isSolved(AkariState s) {
    if (s.conflicts.isNotEmpty) return false;
    for (var i = 0; i < s.cells.length; i++) {
      final need = int.tryParse(s.grid[i]);
      if (need != null &&
          s.beside(i).where((j) => s.cells[j] == 1).length != need)
        return false;
    }
    final lit = s.lit;
    for (var i = 0; i < s.cells.length; i++) {
      if (s.floor(i) && !lit.contains(i)) return false;
    }
    return true;
  }

  @override
  Object encodeMove(AkariMove m) => [m.cell, m.value];

  @override
  AkariMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, value: l[1] as int);
  }

  @override
  bool isMistake(
    AkariState before,
    AkariMove move,
    AkariState after,
    List<AkariMove> solution,
  ) => move.value == 1 && !solution.any((m) => m.cell == move.cell);

  @override
  Hint<AkariMove>? hint(
    AkariState s,
    List<AkariMove> solution,
    List<AkariMove> history,
  ) {
    final right = {for (final m in solution) m.cell};
    for (var i = 0; i < s.cells.length; i++) {
      if (s.cells[i] == 1 && !right.contains(i))
        return Hint.move((cell: i, value: 0));
    }
    for (final m in solution) {
      if (s.cells[m.cell] != 1) return Hint.move(m);
    }
    return null;
  }
}
