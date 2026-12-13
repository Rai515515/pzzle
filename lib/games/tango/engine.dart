import '../../core/engine.dart';

/// Cell values: 0 empty, 1 sun, 2 moon.
class TangoState {
  const TangoState(this.n, this.cells, this.given, this.signs);
  final int n;
  final List<int> cells;
  final List<bool> given;

  /// (a, b, equal): neighbouring cells that must match or differ.
  final List<(int, int, bool)> signs;

  Set<int> get conflicts {
    final bad = <int>{};
    for (var a = 0; a < n; a++) {
      for (final line in [
        [for (var b = 0; b < n; b++) a * n + b],
        [for (var b = 0; b < n; b++) b * n + a],
      ]) {
        for (var v = 1; v <= 2; v++) {
          final same = line.where((i) => cells[i] == v).toList();
          if (same.length > n ~/ 2) bad.addAll(same);
        }
        for (var j = 0; j + 2 < n; j++) {
          final v = cells[line[j]];
          if (v != 0 && cells[line[j + 1]] == v && cells[line[j + 2]] == v)
            bad.addAll(line.sublist(j, j + 3));
        }
      }
    }
    for (final (a, b, equal) in signs) {
      if (cells[a] != 0 && cells[b] != 0 && (cells[a] == cells[b]) != equal)
        bad.addAll([a, b]);
    }
    return bad;
  }
}

typedef TangoMove = ({int cell, int value});

class TangoEngine extends PuzzleEngine<TangoState, TangoMove> {
  const TangoEngine();

  @override
  TangoState load(Map<String, dynamic> data) {
    final rows = (data['givens'] as List).cast<String>();
    final cells = [for (final c in rows.join().split('')) '.SM'.indexOf(c)];
    return TangoState(
      rows.length,
      List.unmodifiable(cells),
      List.unmodifiable(cells.map((v) => v != 0)),
      [
        for (final s in (data['signs'] as List?) ?? const [])
          ((s as List)[0] as int, s[1] as int, s[2] == '='),
      ],
    );
  }

  @override
  List<TangoMove> legalMoves(TangoState s) => [
    for (var i = 0; i < s.cells.length; i++)
      if (!s.given[i])
        for (var v = 0; v <= 2; v++)
          if (s.cells[i] != v) (cell: i, value: v),
  ];

  @override
  TangoState? apply(TangoState s, TangoMove m) {
    if (m.cell < 0 || m.cell >= s.cells.length || m.value < 0 || m.value > 2)
      return null;
    if (s.given[m.cell] || s.cells[m.cell] == m.value) return null;
    return TangoState(
      s.n,
      List.unmodifiable(List.of(s.cells)..[m.cell] = m.value),
      s.given,
      s.signs,
    );
  }

  @override
  bool isSolved(TangoState s) => !s.cells.contains(0) && s.conflicts.isEmpty;

  @override
  Object encodeMove(TangoMove m) => [m.cell, m.value];

  @override
  TangoMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, value: l[1] as int);
  }

  /// A rule broken by the new symbol costs; passing through the tap cycle does not.
  @override
  bool isMistake(
    TangoState before,
    TangoMove move,
    TangoState after,
    List<TangoMove> solution,
  ) => false;

  @override
  Hint<TangoMove>? hint(
    TangoState s,
    List<TangoMove> solution,
    List<TangoMove> history,
  ) {
    for (final m in solution) {
      if (s.cells[m.cell] != m.value) return Hint.move(m);
    }
    return null;
  }
}
