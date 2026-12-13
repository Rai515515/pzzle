import '../../core/engine.dart';

class FlowState {
  const FlowState(this.w, this.h, this.pairs, this.walls, this.paths);
  final int w;
  final int h;
  final List<List<int>> pairs;
  final Set<int> walls;

  /// One path per colour; empty while unconnected.
  final List<List<int>> paths;

  bool adjacent(int a, int b) =>
      (a % w - b % w).abs() + (a ~/ w - b ~/ w).abs() == 1;

  /// The colour whose endpoint sits on [cell], if any.
  int? endpoint(int cell) {
    for (var c = 0; c < pairs.length; c++) {
      if (pairs[c].contains(cell)) return c;
    }
    return null;
  }
}

/// Lay a whole path for a colour, or clear it with an empty cell list.
typedef FlowMove = ({int colour, List<int> cells});

class FlowEngine extends PuzzleEngine<FlowState, FlowMove> {
  const FlowEngine();

  @override
  FlowState load(Map<String, dynamic> data) {
    final pairs = [
      for (final p in data['pairs'] as List) (p as List).cast<int>().toList(),
    ];
    return FlowState(
      data['w'] as int,
      data['h'] as int,
      pairs,
      ((data['walls'] as List?) ?? const []).cast<int>().toSet(),
      List.generate(pairs.length, (_) => const <int>[]),
    );
  }

  /// Only clearing moves are enumerable; drawn paths are free-form.
  @override
  List<FlowMove> legalMoves(FlowState s) => [
    for (var c = 0; c < s.pairs.length; c++)
      if (s.paths[c].isNotEmpty) (colour: c, cells: const []),
  ];

  bool _validPath(FlowState s, int colour, List<int> cells) {
    if (cells.length < 2 || cells.toSet().length != cells.length) return false;
    final ends = s.pairs[colour];
    if (!(cells.first == ends[0] && cells.last == ends[1]) &&
        !(cells.first == ends[1] && cells.last == ends[0])) {
      return false;
    }
    for (var i = 0; i < cells.length; i++) {
      final c = cells[i];
      if (c < 0 || c >= s.w * s.h || s.walls.contains(c)) return false;
      final end = s.endpoint(c);
      if (end != null && end != colour) return false;
      if (i > 0 && !s.adjacent(cells[i - 1], c)) return false;
    }
    return true;
  }

  List<int> _normal(List<int> cells) =>
      cells.isEmpty || cells.first <= cells.last
      ? cells
      : cells.reversed.toList();

  @override
  FlowState? apply(FlowState s, FlowMove m) {
    if (m.colour < 0 || m.colour >= s.pairs.length) return null;
    final current = s.paths[m.colour];
    if (m.cells.isEmpty) {
      if (current.isEmpty) return null;
    } else {
      if (!_validPath(s, m.colour, m.cells)) return null;
      if (_normal(current).join(',') == _normal(m.cells).join(',')) return null;
    }
    final cut = m.cells.toSet();
    final paths = [
      for (var c = 0; c < s.paths.length; c++)
        if (c == m.colour)
          List<int>.unmodifiable(m.cells)
        else if (s.paths[c].any(cut.contains))
          const <int>[]
        else
          s.paths[c],
    ];
    return FlowState(s.w, s.h, s.pairs, s.walls, paths);
  }

  @override
  bool isSolved(FlowState s) {
    final covered = <int>{};
    for (var c = 0; c < s.pairs.length; c++) {
      if (!_validPath(s, c, s.paths[c])) return false;
      covered.addAll(s.paths[c]);
    }
    return covered.length == s.w * s.h - s.walls.length;
  }

  @override
  Object encodeMove(FlowMove m) => [m.colour, ...m.cells];

  @override
  FlowMove decodeMove(Object? json) {
    final l = (json! as List).cast<int>();
    return (colour: l.first, cells: l.sublist(1));
  }

  @override
  bool sameMove(FlowMove a, FlowMove b) =>
      a.colour == b.colour &&
      _normal(a.cells).join(',') == _normal(b.cells).join(',');

  @override
  Hint<FlowMove>? hint(
    FlowState s,
    List<FlowMove> solution,
    List<FlowMove> history,
  ) {
    for (final m in solution) {
      if (_normal(s.paths[m.colour]).join(',') != _normal(m.cells).join(','))
        return Hint.move(m);
    }
    return null;
  }
}
