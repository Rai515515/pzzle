import '../../core/engine.dart';

/// Each tube is a string of colour letters, bottom first.
class WaterState {
  const WaterState(this.size, this.caps, this.tubes);
  final int size;
  final List<int> caps;
  final List<String> tubes;
}

typedef Pour = ({int from, int to});

class WaterEngine extends PuzzleEngine<WaterState, Pour> {
  const WaterEngine();

  @override
  WaterState load(Map<String, dynamic> data) => WaterState(
    data['size'] as int,
    List.unmodifiable((data['caps'] as List).cast<int>()),
    List.unmodifiable((data['tubes'] as List).cast<String>()),
  );

  @override
  List<Pour> legalMoves(WaterState s) => [
    for (var a = 0; a < s.tubes.length; a++)
      for (var b = 0; b < s.tubes.length; b++)
        if (apply(s, (from: a, to: b)) != null) (from: a, to: b),
  ];

  @override
  WaterState? apply(WaterState s, Pour m) {
    final n = s.tubes.length;
    if (m.from < 0 || m.to < 0 || m.from >= n || m.to >= n || m.from == m.to)
      return null;
    final src = s.tubes[m.from];
    final dst = s.tubes[m.to];
    if (src.isEmpty || dst.length >= s.caps[m.to]) return null;
    final top = src[src.length - 1];
    if (dst.isNotEmpty && dst[dst.length - 1] != top) return null;
    var run = 1;
    while (run < src.length && src[src.length - 1 - run] == top) {
      run++;
    }
    final room = s.caps[m.to] - dst.length;
    final amount = run < room ? run : room;
    final next = List.of(s.tubes);
    next[m.from] = src.substring(0, src.length - amount);
    next[m.to] = dst + top * amount;
    return WaterState(s.size, s.caps, List.unmodifiable(next));
  }

  /// Every tube is empty or holds all of one colour.
  @override
  bool isSolved(WaterState s) => s.tubes.every(
    (t) => t.isEmpty || (t.length == s.size && t == t[0] * t.length),
  );

  @override
  bool isLost(WaterState s) => !isSolved(s) && legalMoves(s).isEmpty;

  @override
  Object encodeMove(Pour m) => [m.from, m.to];

  @override
  Pour decodeMove(Object? json) {
    final l = json! as List;
    return (from: l[0] as int, to: l[1] as int);
  }
}
