import '../../core/engine.dart';

class Run {
  const Run(this.total, this.cells);
  final int total;
  final List<int> cells;
}

class KakuroState {
  const KakuroState(
    this.w,
    this.h,
    this.white,
    this.clues,
    this.runs,
    this.values,
  );
  final int w;
  final int h;
  final List<bool> white;

  /// Clue cell -> (down total, across total); 0 means none.
  final Map<int, (int, int)> clues;
  final List<Run> runs;
  final List<int> values;

  /// Cells in runs that repeat a digit, overshoot, or finish with a wrong sum.
  Set<int> get conflicts {
    final bad = <int>{};
    for (final run in runs) {
      final used = [for (final i in run.cells) values[i]]
          .where((v) => v != 0)
          .toList();
      final sum = used.fold(0, (a, b) => a + b);
      if (used.toSet().length != used.length) {
        bad.addAll(
          run.cells.where((i) => used.where((v) => v == values[i]).length > 1),
        );
      }
      if (sum > run.total ||
          (used.length == run.cells.length && sum != run.total)) {
        bad.addAll(run.cells.where((i) => values[i] != 0));
      }
    }
    return bad;
  }
}

typedef KakuroMove = ({int cell, int digit});

class KakuroEngine extends PuzzleEngine<KakuroState, KakuroMove> {
  const KakuroEngine();

  @override
  KakuroState load(Map<String, dynamic> data) {
    final rows = (data['grid'] as List).cast<String>();
    final w = rows.first.length, h = rows.length;
    final white = [for (final c in rows.join().split('')) c == '.'];
    final clues = {
      for (final c in data['clues'] as List)
        (c as List)[0] as int: (c[1] as int, c[2] as int),
    };
    final runs = <Run>[];
    for (final MapEntry(key: i, value: (down, across)) in clues.entries) {
      for (final (total, step) in [(across, 1), (down, w)]) {
        if (total == 0) continue;
        final cells = <int>[];
        for (
          var j = i + step;
          j < w * h && (step != 1 || j ~/ w == i ~/ w) && white[j];
          j += step
        ) {
          cells.add(j);
        }
        runs.add(Run(total, cells));
      }
    }
    return KakuroState(w, h, white, clues, runs, List.filled(w * h, 0));
  }

  @override
  List<KakuroMove> legalMoves(KakuroState s) => [
    for (var i = 0; i < s.values.length; i++)
      if (s.white[i])
        for (var d = 0; d <= 9; d++)
          if (d != s.values[i]) (cell: i, digit: d),
  ];

  @override
  KakuroState? apply(KakuroState s, KakuroMove m) {
    if (m.cell < 0 || m.cell >= s.values.length || m.digit < 0 || m.digit > 9)
      return null;
    if (!s.white[m.cell] || s.values[m.cell] == m.digit) return null;
    return KakuroState(
      s.w,
      s.h,
      s.white,
      s.clues,
      s.runs,
      List.unmodifiable(List.of(s.values)..[m.cell] = m.digit),
    );
  }

  @override
  bool isSolved(KakuroState s) {
    for (var i = 0; i < s.values.length; i++) {
      if (s.white[i] && s.values[i] == 0) return false;
    }
    return s.conflicts.isEmpty;
  }

  @override
  Object encodeMove(KakuroMove m) => [m.cell, m.digit];

  @override
  KakuroMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, digit: l[1] as int);
  }

  @override
  bool isMistake(
    KakuroState before,
    KakuroMove move,
    KakuroState after,
    List<KakuroMove> solution,
  ) =>
      move.digit != 0 &&
      solution.any((m) => m.cell == move.cell && m.digit != move.digit);

  @override
  Hint<KakuroMove>? hint(
    KakuroState s,
    List<KakuroMove> solution,
    List<KakuroMove> history,
  ) {
    for (final m in solution) {
      if (s.values[m.cell] != m.digit) return Hint.move(m);
    }
    return null;
  }
}
