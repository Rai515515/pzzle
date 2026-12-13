import '../../core/engine.dart';

/// Cell values: 0 blank, 1 inked, 2 crossed out.
class NonoState {
  const NonoState(this.rows, this.cols, this.cells);
  final List<List<int>> rows;
  final List<List<int>> cols;
  final List<int> cells;
  int get w => cols.length;
  int get h => rows.length;

  List<int> rowCells(int y) => cells.sublist(y * w, (y + 1) * w);
  List<int> colCells(int x) => [for (var y = 0; y < h; y++) cells[y * w + x]];

  /// A -1 in [clue] is a smudged number: any block of at least one.
  static bool satisfies(List<int> line, List<int> clue) {
    final runs = <int>[];
    var n = 0;
    for (final v in [...line, 0]) {
      if (v == 1) {
        n++;
      } else if (n > 0) {
        runs.add(n);
        n = 0;
      }
    }
    if (runs.length != clue.length) return false;
    for (var i = 0; i < runs.length; i++) {
      if (clue[i] != -1 && clue[i] != runs[i]) return false;
    }
    return true;
  }
}

typedef NonoMove = ({int cell, int value});

class NonoEngine extends PuzzleEngine<NonoState, NonoMove> {
  const NonoEngine();

  @override
  NonoState load(Map<String, dynamic> data) {
    List<List<int>> clues(Object? j) => [
      for (final c in j! as List) (c as List).cast<int>().toList(),
    ];
    final rows = clues(data['rows']);
    final cols = clues(data['cols']);
    return NonoState(rows, cols, List.filled(rows.length * cols.length, 0));
  }

  @override
  List<NonoMove> legalMoves(NonoState s) => [
    for (var i = 0; i < s.cells.length; i++)
      for (var v = 0; v <= 2; v++)
        if (s.cells[i] != v) (cell: i, value: v),
  ];

  @override
  NonoState? apply(NonoState s, NonoMove m) {
    if (m.cell < 0 || m.cell >= s.cells.length || m.value < 0 || m.value > 2)
      return null;
    if (s.cells[m.cell] == m.value) return null;
    return NonoState(
      s.rows,
      s.cols,
      List.unmodifiable(List.of(s.cells)..[m.cell] = m.value),
    );
  }

  @override
  bool isSolved(NonoState s) {
    for (var y = 0; y < s.h; y++) {
      if (!NonoState.satisfies(s.rowCells(y), s.rows[y])) return false;
    }
    for (var x = 0; x < s.w; x++) {
      if (!NonoState.satisfies(s.colCells(x), s.cols[x])) return false;
    }
    return true;
  }

  @override
  Object encodeMove(NonoMove m) => [m.cell, m.value];

  @override
  NonoMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, value: l[1] as int);
  }

  @override
  bool isMistake(
    NonoState before,
    NonoMove move,
    NonoState after,
    List<NonoMove> solution,
  ) => move.value == 1 && !solution.any((m) => m.cell == move.cell);

  @override
  Hint<NonoMove>? hint(
    NonoState s,
    List<NonoMove> solution,
    List<NonoMove> history,
  ) {
    final ink = {for (final m in solution) m.cell};
    for (var i = 0; i < s.cells.length; i++) {
      if (s.cells[i] == 1 && !ink.contains(i))
        return Hint.move((cell: i, value: 2));
    }
    for (final m in solution) {
      if (s.cells[m.cell] != 1) return Hint.move(m);
    }
    return null;
  }
}
