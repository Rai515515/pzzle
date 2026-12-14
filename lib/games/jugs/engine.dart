import 'dart:math';

import '../../core/engine.dart';
import '../../core/search.dart';

class JugState {
  const JugState(this.caps, this.fill, this.goal, this.tap);
  final List<int> caps;
  final List<int> fill;
  final int goal;

  /// Whether there is a tap to fill from and a sink to empty into.
  final bool tap;
}

/// -1 as [from] is the tap; -1 as [to] is the sink.
typedef PourMove = ({int from, int to});

class JugEngine extends PuzzleEngine<JugState, PourMove> {
  const JugEngine();

  @override
  JugState load(Map<String, dynamic> data) => JugState(
    (data['caps'] as List).cast<int>(),
    List<int>.unmodifiable((data['fill'] as List).cast<int>()),
    data['goal'] as int,
    data['tap'] == true,
  );

  @override
  List<PourMove> legalMoves(JugState s) => [
    for (var a = -1; a < s.caps.length; a++)
      for (var b = -1; b < s.caps.length; b++)
        if (apply(s, (from: a, to: b)) != null) (from: a, to: b),
  ];

  @override
  JugState? apply(JugState s, PourMove move) {
    final (from: a, to: b) = move;
    final n = s.caps.length;
    if (a == b || a < -1 || b < -1 || a >= n || b >= n) return null;
    if ((a < 0 || b < 0) && !s.tap) return null;
    final fill = List.of(s.fill);
    if (a < 0) {
      fill[b] = s.caps[b];
    } else if (b < 0) {
      fill[a] = 0;
    } else {
      final poured = min(fill[a], s.caps[b] - fill[b]);
      fill[a] -= poured;
      fill[b] += poured;
    }
    for (var i = 0; i < n; i++) {
      if (fill[i] != s.fill[i]) {
        return JugState(s.caps, List.unmodifiable(fill), s.goal, s.tap);
      }
    }
    return null;
  }

  @override
  bool isSolved(JugState s) => s.fill.contains(s.goal);

  @override
  Object encodeMove(PourMove move) => [move.from, move.to];

  @override
  PourMove decodeMove(Object? json) {
    final list = (json! as List).cast<int>();
    return (from: list[0], to: list[1]);
  }

  @override
  Hint<PourMove>? hint(
    JugState s,
    List<PourMove> solution,
    List<PourMove> history,
  ) => searchHint(this, s, (t) => t.fill.join(','));
}
