import '../../core/engine.dart';

typedef Point2 = (int, int);

class KnotState {
  const KnotState(this.holes, this.edges, this.at, this.pinned);
  final List<Point2> holes;
  final List<(int, int)> edges;

  /// The hole each dot sits in.
  final List<int> at;
  final Set<int> pinned;

  static int _cross(Point2 o, Point2 a, Point2 b) =>
      (a.$1 - o.$1) * (b.$2 - o.$2) - (a.$2 - o.$2) * (b.$1 - o.$1);

  static bool _on(Point2 p, Point2 a, Point2 b) =>
      _cross(a, b, p) == 0 &&
      p.$1 >= (a.$1 < b.$1 ? a.$1 : b.$1) &&
      p.$1 <= (a.$1 > b.$1 ? a.$1 : b.$1) &&
      p.$2 >= (a.$2 < b.$2 ? a.$2 : b.$2) &&
      p.$2 <= (a.$2 > b.$2 ? a.$2 : b.$2);

  /// Strings that cross another string or run through a dot.
  Set<int> get tangled {
    Point2 pos(int n) => holes[at[n]];
    final bad = <int>{};
    for (var i = 0; i < edges.length; i++) {
      final (a, b) = edges[i];
      for (var n = 0; n < at.length; n++) {
        if (n != a && n != b && _on(pos(n), pos(a), pos(b))) bad.add(i);
      }
      for (var j = i + 1; j < edges.length; j++) {
        final (c, d) = edges[j];
        if ({a, b, c, d}.length < 4) continue;
        final p = pos(a), q = pos(b), r = pos(c), s = pos(d);
        if (_cross(p, q, r) * _cross(p, q, s) < 0 &&
            _cross(r, s, p) * _cross(r, s, q) < 0)
          bad.addAll([i, j]);
      }
    }
    return bad;
  }
}

typedef DotMove = ({int dot, int hole});

class KnotEngine extends PuzzleEngine<KnotState, DotMove> {
  const KnotEngine();

  @override
  KnotState load(Map<String, dynamic> data) => KnotState(
    [
      for (final h in data['holes'] as List)
        ((h as List)[0] as int, h[1] as int),
    ],
    [
      for (final e in data['edges'] as List)
        ((e as List)[0] as int, e[1] as int),
    ],
    List.unmodifiable((data['at'] as List).cast<int>()),
    {...((data['pinned'] as List?) ?? const []).cast<int>()},
  );

  @override
  List<DotMove> legalMoves(KnotState s) => [
    for (var n = 0; n < s.at.length; n++)
      for (var h = 0; h < s.holes.length; h++)
        if (apply(s, (dot: n, hole: h)) != null) (dot: n, hole: h),
  ];

  @override
  KnotState? apply(KnotState s, DotMove m) {
    if (m.dot < 0 ||
        m.dot >= s.at.length ||
        m.hole < 0 ||
        m.hole >= s.holes.length)
      return null;
    if (s.pinned.contains(m.dot) || s.at.contains(m.hole)) return null;
    return KnotState(
      s.holes,
      s.edges,
      List.unmodifiable(List.of(s.at)..[m.dot] = m.hole),
      s.pinned,
    );
  }

  @override
  bool isSolved(KnotState s) => s.tangled.isEmpty;

  @override
  Object encodeMove(DotMove m) => [m.dot, m.hole];

  @override
  DotMove decodeMove(Object? json) {
    final l = json! as List;
    return (dot: l[0] as int, hole: l[1] as int);
  }
}
