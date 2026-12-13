import '../../core/engine.dart';

/// Pieces: 1 '/', 2 '\', 3 half-silvered '/', 4 half-silvered '\'.
/// Directions: 0 north, 1 east, 2 south, 3 west.
class LaserState {
  const LaserState(
    this.w,
    this.h,
    this.source,
    this.dir,
    this.walls,
    this.targets,
    this.mirrors,
    this.splitters,
    this.placed,
  );
  final int w;
  final int h;
  final int source;
  final int dir;
  final Set<int> walls;
  final Set<int> targets;
  final int mirrors;
  final int splitters;
  final Map<int, int> placed;

  int get mirrorsLeft => mirrors - placed.values.where((k) => k < 3).length;
  int get splittersLeft => splitters - placed.values.where((k) => k > 2).length;

  /// Beam segments (from, to) and the cells the light passes through.
  (List<(int, int)>, Set<int>) trace() {
    const steps = [(0, -1), (1, 0), (0, 1), (-1, 0)];
    const slash = [1, 0, 3, 2], back = [3, 2, 1, 0];
    final segments = <(int, int)>[];
    final lit = <int>{};
    final seen = <int>{};
    final queue = [(source, dir)];
    while (queue.isNotEmpty) {
      final (cell, d) = queue.removeLast();
      final x = cell % w + steps[d].$1, y = cell ~/ w + steps[d].$2;
      if (x < 0 || y < 0 || x >= w || y >= h) continue;
      final i = y * w + x;
      if (walls.contains(i) || !seen.add(i * 4 + d)) continue;
      segments.add((cell, i));
      lit.add(i);
      final kind = placed[i];
      if (kind == null) {
        queue.add((i, d));
        continue;
      }
      queue.add((i, kind.isOdd ? slash[d] : back[d]));
      if (kind > 2) queue.add((i, d));
    }
    return (segments, lit);
  }
}

typedef LaserMove = ({int cell, int kind});

class LaserEngine extends PuzzleEngine<LaserState, LaserMove> {
  const LaserEngine();

  @override
  LaserState load(Map<String, dynamic> data) {
    final source = (data['source'] as List).cast<int>();
    return LaserState(
      data['w'] as int,
      data['h'] as int,
      source[0],
      source[1],
      {...(data['walls'] as List).cast<int>()},
      {...(data['targets'] as List).cast<int>()},
      (data['mirrors'] as int?) ?? 0,
      (data['splitters'] as int?) ?? 0,
      const {},
    );
  }

  @override
  List<LaserMove> legalMoves(LaserState s) => [
    for (var i = 0; i < s.w * s.h; i++)
      for (var k = 0; k <= 4; k++)
        if (apply(s, (cell: i, kind: k)) != null) (cell: i, kind: k),
  ];

  @override
  LaserState? apply(LaserState s, LaserMove m) {
    if (m.cell < 0 || m.cell >= s.w * s.h || m.kind < 0 || m.kind > 4)
      return null;
    if (s.walls.contains(m.cell) ||
        s.targets.contains(m.cell) ||
        (s.placed[m.cell] ?? 0) == m.kind)
      return null;
    final placed = Map.of(s.placed)..remove(m.cell);
    if (m.kind > 0) placed[m.cell] = m.kind;
    final next = LaserState(
      s.w,
      s.h,
      s.source,
      s.dir,
      s.walls,
      s.targets,
      s.mirrors,
      s.splitters,
      Map.unmodifiable(placed),
    );
    return next.mirrorsLeft < 0 || next.splittersLeft < 0 ? null : next;
  }

  @override
  bool isSolved(LaserState s) => s.trace().$2.containsAll(s.targets);

  @override
  Object encodeMove(LaserMove m) => [m.cell, m.kind];

  @override
  LaserMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, kind: l[1] as int);
  }

  @override
  Hint<LaserMove>? hint(
    LaserState s,
    List<LaserMove> solution,
    List<LaserMove> history,
  ) {
    final want = {for (final m in solution) m.cell: m.kind};
    for (final e in s.placed.entries) {
      if (want[e.key] != e.value) return Hint.move((cell: e.key, kind: 0));
    }
    for (final m in solution) {
      if (s.placed[m.cell] != m.kind) return Hint.move(m);
    }
    return null;
  }
}
