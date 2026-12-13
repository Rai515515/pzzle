import '../../core/engine.dart';

class SudokuState {
  const SudokuState(
    this.size,
    this.boxW,
    this.boxH,
    this.diagonals,
    this.values,
    this.given,
  );
  final int size;
  final int boxW;
  final int boxH;
  final bool diagonals;
  final List<int> values;
  final List<bool> given;

  Iterable<List<int>> get units sync* {
    for (var a = 0; a < size; a++) {
      yield [for (var b = 0; b < size; b++) a * size + b];
      yield [for (var b = 0; b < size; b++) b * size + a];
    }
    for (var r = 0; r < size; r += boxH) {
      for (var c = 0; c < size; c += boxW) {
        yield [
          for (var y = r; y < r + boxH; y++)
            for (var x = c; x < c + boxW; x++) y * size + x,
        ];
      }
    }
    if (diagonals) {
      yield [for (var i = 0; i < size; i++) i * size + i];
      yield [for (var i = 0; i < size; i++) i * size + size - 1 - i];
    }
  }

  /// Cells whose digit repeats within a row, column, box or diagonal.
  Set<int> get conflicts {
    final bad = <int>{};
    for (final unit in units) {
      final seen = <int, int>{};
      for (final i in unit) {
        final v = values[i];
        if (v == 0) continue;
        final other = seen[v];
        if (other != null) bad.addAll([other, i]);
        seen[v] = i;
      }
    }
    return bad;
  }
}

typedef SudokuMove = ({int cell, int digit});

class SudokuEngine extends PuzzleEngine<SudokuState, SudokuMove> {
  const SudokuEngine();

  @override
  SudokuState load(Map<String, dynamic> data) {
    final values = [
      for (final row in (data['givens'] as List).cast<String>())
        for (var i = 0; i < row.length; i++)
          row[i] == '.' ? 0 : int.parse(row[i]),
    ];
    return SudokuState(
      data['size'] as int,
      data['boxW'] as int,
      data['boxH'] as int,
      data['diagonals'] as bool,
      List.unmodifiable(values),
      List.unmodifiable(values.map((v) => v != 0)),
    );
  }

  @override
  List<SudokuMove> legalMoves(SudokuState s) => [
    for (var i = 0; i < s.values.length; i++)
      if (!s.given[i])
        for (var d = 0; d <= s.size; d++)
          if (d != s.values[i]) (cell: i, digit: d),
  ];

  @override
  SudokuState? apply(SudokuState s, SudokuMove m) {
    if (m.cell < 0 ||
        m.cell >= s.values.length ||
        m.digit < 0 ||
        m.digit > s.size)
      return null;
    if (s.given[m.cell] || s.values[m.cell] == m.digit) return null;
    final next = List.of(s.values)..[m.cell] = m.digit;
    return SudokuState(
      s.size,
      s.boxW,
      s.boxH,
      s.diagonals,
      List.unmodifiable(next),
      s.given,
    );
  }

  @override
  bool isSolved(SudokuState s) => !s.values.contains(0) && s.conflicts.isEmpty;

  @override
  Object encodeMove(SudokuMove m) => [m.cell, m.digit];

  @override
  SudokuMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, digit: l[1] as int);
  }

  @override
  bool isMistake(
    SudokuState before,
    SudokuMove move,
    SudokuState after,
    List<SudokuMove> solution,
  ) =>
      move.digit != 0 &&
      solution.any((m) => m.cell == move.cell && m.digit != move.digit);

  @override
  Hint<SudokuMove>? hint(
    SudokuState s,
    List<SudokuMove> solution,
    List<SudokuMove> history,
  ) {
    for (final m in solution) {
      if (s.values[m.cell] != m.digit) return Hint.move(m);
    }
    return null;
  }
}
