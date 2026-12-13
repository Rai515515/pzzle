import '../../core/engine.dart';

class PegState {
  const PegState(
    this.w,
    this.h,
    this.holes,
    this.pegs,
    this.diagonal,
    this.goal,
  );
  final int w;
  final int h;
  final Set<int> holes;
  final Set<int> pegs;
  final bool diagonal;
  final int? goal;

  /// The hole jumped over, or null when [from] to [to] is not a jump line.
  int? middle(int from, int to) {
    final dx = to % w - from % w, dy = to ~/ w - from ~/ w;
    final straight = (dx.abs() == 2 && dy == 0) || (dx == 0 && dy.abs() == 2);
    final slant = diagonal && dx == dy && dx.abs() == 2;
    return straight || slant ? from + (dy ~/ 2) * w + dx ~/ 2 : null;
  }
}

typedef Jump = ({int from, int to});

class PegEngine extends PuzzleEngine<PegState, Jump> {
  const PegEngine();

  @override
  PegState load(Map<String, dynamic> data) {
    final rows = (data['board'] as List).cast<String>();
    var w = 0;
    for (final r in rows) {
      if (r.length > w) w = r.length;
    }
    final holes = <int>{}, pegs = <int>{};
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] != ' ') holes.add(y * w + x);
        if (rows[y][x] == 'o') pegs.add(y * w + x);
      }
    }
    return PegState(
      w,
      rows.length,
      holes,
      pegs,
      data['diagonal'] == true,
      data['goal'] as int?,
    );
  }

  @override
  List<Jump> legalMoves(PegState s) => [
    for (final from in s.pegs)
      for (final to in s.holes)
        if (apply(s, (from: from, to: to)) != null) (from: from, to: to),
  ];

  @override
  PegState? apply(PegState s, Jump m) {
    if (!s.pegs.contains(m.from) ||
        !s.holes.contains(m.to) ||
        s.pegs.contains(m.to))
      return null;
    final over = s.middle(m.from, m.to);
    if (over == null || !s.pegs.contains(over)) return null;
    final pegs = {...s.pegs}
      ..remove(m.from)
      ..remove(over)
      ..add(m.to);
    return PegState(s.w, s.h, s.holes, pegs, s.diagonal, s.goal);
  }

  /// One peg left, on the ringed hole when there is one.
  @override
  bool isSolved(PegState s) =>
      s.pegs.length == 1 && (s.goal == null || s.pegs.contains(s.goal));

  @override
  bool isLost(PegState s) => !isSolved(s) && legalMoves(s).isEmpty;

  @override
  Object encodeMove(Jump m) => [m.from, m.to];

  @override
  Jump decodeMove(Object? json) {
    final l = json! as List;
    return (from: l[0] as int, to: l[1] as int);
  }
}
