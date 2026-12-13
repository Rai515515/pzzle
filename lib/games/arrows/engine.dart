import '../../core/engine.dart';

class Arrow {
  const Arrow(this.cells, this.dir);

  /// Tail first, head last.
  final List<int> cells;

  /// 0 up, 1 right, 2 down, 3 left.
  final int dir;
}

class ArrowState {
  const ArrowState(
    this.w,
    this.h,
    this.arrows,
    this.stones,
    this.plates,
    this.flip,
    this.gone,
    this.hearts,
  );
  final int w;
  final int h;
  final List<Arrow> arrows;
  final Set<int> stones;
  final Map<int, String> plates;
  final bool flip;
  final Set<int> gone;
  final int hearts;

  /// Cells crossed by arrow [k] on its way out, and whether it gets out.
  ({bool free, List<int> path}) flight(int k) {
    final busy = {...stones};
    for (var j = 0; j < arrows.length; j++) {
      if (j != k && !gone.contains(j)) busy.addAll(arrows[j].cells);
    }
    var d = arrows[k].dir;
    var x = arrows[k].cells.last % w;
    var y = arrows[k].cells.last ~/ w;
    final path = <int>[];
    final seen = <int>{};
    while (true) {
      x += const [0, 1, 0, -1][d];
      y += const [-1, 0, 1, 0][d];
      if (x < 0 || y < 0 || x >= w || y >= h) return (free: true, path: path);
      final i = y * w + x;
      path.add(i);
      if (busy.contains(i) || !seen.add(i * 4 + d))
        return (free: false, path: path);
      final plate = plates[i];
      if (plate != null)
        d = (plate == '/' ? const [1, 0, 3, 2] : const [3, 2, 1, 0])[d];
    }
  }
}

/// A move taps one arrow.
class ArrowEngine extends PuzzleEngine<ArrowState, int> {
  const ArrowEngine();

  @override
  ArrowState load(Map<String, dynamic> data) => ArrowState(
    data['w'] as int,
    data['h'] as int,
    [
      for (final p in data['pieces'] as List)
        Arrow(
          ((p as Map)['cells'] as List).cast<int>().toList(),
          p['dir'] as int,
        ),
    ],
    ((data['stones'] as List?) ?? const []).cast<int>().toSet(),
    {
      for (final e in ((data['plates'] as Map?) ?? const {}).entries)
        int.parse(e.key as String): e.value as String,
    },
    data['flip'] == true,
    const {},
    3,
  );

  @override
  List<int> legalMoves(ArrowState s) => [
    for (var k = 0; k < s.arrows.length; k++)
      if (!s.gone.contains(k) && s.hearts > 0) k,
  ];

  /// A blocked tap is allowed but costs a heart.
  @override
  ArrowState? apply(ArrowState s, int move) {
    if (s.hearts <= 0 ||
        move < 0 ||
        move >= s.arrows.length ||
        s.gone.contains(move))
      return null;
    final flight = s.flight(move);
    if (!flight.free) {
      return ArrowState(
        s.w,
        s.h,
        s.arrows,
        s.stones,
        s.plates,
        s.flip,
        s.gone,
        s.hearts - 1,
      );
    }
    var plates = s.plates;
    if (s.flip) {
      plates = {...plates};
      for (final i in flight.path) {
        if (plates[i] != null) plates[i] = plates[i] == '/' ? r'\' : '/';
      }
    }
    return ArrowState(s.w, s.h, s.arrows, s.stones, plates, s.flip, {
      ...s.gone,
      move,
    }, s.hearts);
  }

  @override
  bool isSolved(ArrowState s) => s.gone.length == s.arrows.length;

  @override
  bool isLost(ArrowState s) => s.hearts <= 0;

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;

  @override
  Hint<int>? hint(ArrowState s, List<int> solution, List<int> history) {
    for (final k in solution) {
      if (!s.gone.contains(k))
        return s.flight(k).free ? Hint.move(k) : const Hint.undo();
    }
    return null;
  }
}
