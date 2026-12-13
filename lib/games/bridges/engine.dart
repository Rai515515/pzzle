import '../../core/engine.dart';

class Island {
  const Island(this.x, this.y, this.need);
  final int x;
  final int y;
  final int need;
}

class BridgeState {
  const BridgeState(this.w, this.h, this.islands, this.spans, this.built);
  final int w;
  final int h;
  final List<Island> islands;

  /// Pairs of islands that can see each other (lower index first).
  final List<(int, int)> spans;

  /// Bridges on each span: 0, 1 or 2.
  final List<int> built;

  int degree(int i) {
    var n = 0;
    for (var k = 0; k < spans.length; k++) {
      if (spans[k].$1 == i || spans[k].$2 == i) n += built[k];
    }
    return n;
  }

  bool crosses(int e, int f) {
    bool level((int, int) s) => islands[s.$1].y == islands[s.$2].y;
    if (level(spans[e]) == level(spans[f])) return false;
    final across = level(spans[e]) ? spans[e] : spans[f];
    final down = level(spans[e]) ? spans[f] : spans[e];
    final a = islands[across.$1],
        b = islands[across.$2],
        c = islands[down.$1],
        d = islands[down.$2];
    return a.x < c.x && c.x < b.x && c.y < a.y && a.y < d.y;
  }

  bool get connected {
    final seen = {0};
    final stack = [0];
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      for (var k = 0; k < spans.length; k++) {
        if (built[k] == 0) continue;
        final (a, b) = spans[k];
        if ((a == i || b == i) && seen.add(a + b - i)) stack.add(a + b - i);
      }
    }
    return seen.length == islands.length;
  }
}

typedef BridgeMove = ({int a, int b, int count});

class BridgeEngine extends PuzzleEngine<BridgeState, BridgeMove> {
  const BridgeEngine();

  @override
  BridgeState load(Map<String, dynamic> data) {
    final islands = [
      for (final i in data['islands'] as List)
        Island((i as List)[0] as int, i[1] as int, i[2] as int),
    ];
    final spans = <(int, int)>[];
    for (var a = 0; a < islands.length; a++) {
      for (final right in [true, false]) {
        int? best;
        var dist = 1 << 30;
        for (var b = 0; b < islands.length; b++) {
          final dx = islands[b].x - islands[a].x,
              dy = islands[b].y - islands[a].y;
          final ahead = right ? dy == 0 && dx > 0 : dx == 0 && dy > 0;
          if (ahead && dx + dy < dist) {
            best = b;
            dist = dx + dy;
          }
        }
        if (best != null) spans.add(a < best ? (a, best) : (best, a));
      }
    }
    return BridgeState(
      data['w'] as int,
      data['h'] as int,
      islands,
      spans,
      List.filled(spans.length, 0),
    );
  }

  @override
  List<BridgeMove> legalMoves(BridgeState s) => [
    for (final (a, b) in s.spans)
      for (var n = 0; n <= 2; n++)
        if (apply(s, (a: a, b: b, count: n)) != null) (a: a, b: b, count: n),
  ];

  @override
  BridgeState? apply(BridgeState s, BridgeMove m) {
    final k = s.spans.indexOf(m.a < m.b ? (m.a, m.b) : (m.b, m.a));
    if (k < 0 || m.count < 0 || m.count > 2 || s.built[k] == m.count)
      return null;
    if (m.count > 0) {
      for (var f = 0; f < s.spans.length; f++) {
        if (f != k && s.built[f] > 0 && s.crosses(k, f)) return null;
      }
    }
    return BridgeState(
      s.w,
      s.h,
      s.islands,
      s.spans,
      List.unmodifiable(List.of(s.built)..[k] = m.count),
    );
  }

  /// Every island has its number and all islands are joined.
  @override
  bool isSolved(BridgeState s) {
    for (var i = 0; i < s.islands.length; i++) {
      if (s.degree(i) != s.islands[i].need) return false;
    }
    return s.connected;
  }

  @override
  Object encodeMove(BridgeMove m) => [m.a, m.b, m.count];

  @override
  BridgeMove decodeMove(Object? json) {
    final l = json! as List;
    return (a: l[0] as int, b: l[1] as int, count: l[2] as int);
  }

  @override
  Hint<BridgeMove>? hint(
    BridgeState s,
    List<BridgeMove> solution,
    List<BridgeMove> history,
  ) {
    final want = {for (final m in solution) (m.a, m.b): m.count};
    // Clear wrong bridges first: they may block a right one.
    for (var k = 0; k < s.spans.length; k++) {
      final (a, b) = s.spans[k];
      if (s.built[k] > (want[(a, b)] ?? 0))
        return Hint.move((a: a, b: b, count: want[(a, b)] ?? 0));
    }
    for (var k = 0; k < s.spans.length; k++) {
      final (a, b) = s.spans[k];
      if (s.built[k] < (want[(a, b)] ?? 0))
        return Hint.move((a: a, b: b, count: want[(a, b)]!));
    }
    return null;
  }
}
