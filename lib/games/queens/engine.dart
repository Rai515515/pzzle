import '../../core/engine.dart';

/// Cell values: 0 empty, 1 crown, 2 note ("no crown here").
class QueenState {
  const QueenState(this.n, this.stars, this.region, this.blots, this.cells);
  final int n;
  final int stars;
  final List<int> region;
  final Set<int> blots;
  final List<int> cells;

  bool touching(int a, int b) =>
      a != b && (a % n - b % n).abs() <= 1 && (a ~/ n - b ~/ n).abs() <= 1;

  List<int> get crowns => [
    for (var i = 0; i < cells.length; i++)
      if (cells[i] == 1) i,
  ];

  /// Crowns that break a rule: touching, or too many in a line or region.
  Set<int> get conflicts {
    final q = crowns;
    final bad = <int>{};
    for (final a in q) {
      if (q.any((b) => touching(a, b))) bad.add(a);
    }
    for (final key in [
      (int i) => i ~/ n,
      (int i) => i % n + n,
      (int i) => region[i] + 2 * n,
    ]) {
      final groups = <int, List<int>>{};
      for (final a in q) {
        (groups[key(a)] ??= []).add(a);
      }
      for (final g in groups.values) {
        if (g.length > stars) bad.addAll(g);
      }
    }
    return bad;
  }
}

typedef QueenMove = ({int cell, int value});

class QueenEngine extends PuzzleEngine<QueenState, QueenMove> {
  const QueenEngine();

  @override
  QueenState load(Map<String, dynamic> data) {
    final rows = (data['regions'] as List).cast<String>();
    final text = rows.join();
    return QueenState(
      rows.length,
      data['stars'] as int,
      List.unmodifiable([
        for (var i = 0; i < text.length; i++) text.codeUnitAt(i) - 65,
      ]),
      ((data['blots'] as List?) ?? const []).cast<int>().toSet(),
      List.filled(text.length, 0),
    );
  }

  @override
  List<QueenMove> legalMoves(QueenState s) => [
    for (var i = 0; i < s.cells.length; i++)
      if (!s.blots.contains(i))
        for (var v = 0; v <= 2; v++)
          if (s.cells[i] != v) (cell: i, value: v),
  ];

  @override
  QueenState? apply(QueenState s, QueenMove m) {
    if (m.cell < 0 || m.cell >= s.cells.length || m.value < 0 || m.value > 2)
      return null;
    if (s.blots.contains(m.cell) || s.cells[m.cell] == m.value) return null;
    return QueenState(
      s.n,
      s.stars,
      s.region,
      s.blots,
      List.unmodifiable(List.of(s.cells)..[m.cell] = m.value),
    );
  }

  @override
  bool isSolved(QueenState s) =>
      s.crowns.length == s.n * s.stars && s.conflicts.isEmpty;

  @override
  Object encodeMove(QueenMove m) => [m.cell, m.value];

  @override
  QueenMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, value: l[1] as int);
  }

  @override
  bool isMistake(
    QueenState before,
    QueenMove move,
    QueenState after,
    List<QueenMove> solution,
  ) => move.value == 1 && !solution.any((m) => m.cell == move.cell);

  @override
  Hint<QueenMove>? hint(
    QueenState s,
    List<QueenMove> solution,
    List<QueenMove> history,
  ) {
    final right = {for (final m in solution) m.cell};
    for (final c in s.crowns) {
      if (!right.contains(c)) return Hint.move((cell: c, value: 0));
    }
    for (final m in solution) {
      if (s.cells[m.cell] != 1) return Hint.move(m);
    }
    return null;
  }
}
