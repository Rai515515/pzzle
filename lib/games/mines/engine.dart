import '../../core/engine.dart';

class MineState {
  const MineState(
    this.w,
    this.h,
    this.holes,
    this.mines,
    this.shown,
    this.flags,
    this.boom,
  );
  final int w;
  final int h;
  final Set<int> holes;
  final Set<int> mines;
  final Set<int> shown;
  final Set<int> flags;

  /// The mine that was stepped on, if any.
  final int? boom;

  Iterable<int> neighbours(int i) sync* {
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final x = i % w + dx;
        final y = i ~/ w + dy;
        if ((dx != 0 || dy != 0) &&
            x >= 0 &&
            y >= 0 &&
            x < w &&
            y < h &&
            !holes.contains(y * w + x)) {
          yield y * w + x;
        }
      }
    }
  }

  int number(int i) => neighbours(i).where(mines.contains).length;
  int get safeTotal => w * h - holes.length - mines.length;
}

/// action 0 opens a square, 1 plants or lifts a flag.
typedef MineMove = ({int cell, int action});

class MineEngine extends PuzzleEngine<MineState, MineMove> {
  const MineEngine();

  Set<int> _open(MineState s, Set<int> shown, int start) {
    final next = {...shown};
    final stack = [start];
    while (stack.isNotEmpty) {
      final c = stack.removeLast();
      if (s.flags.contains(c) || !next.add(c)) continue;
      if (s.number(c) == 0) stack.addAll(s.neighbours(c));
    }
    return next;
  }

  @override
  MineState load(Map<String, dynamic> data) {
    Set<int> ints(String key) =>
        ((data[key] as List?) ?? const []).cast<int>().toSet();
    var s = MineState(
      data['w'] as int,
      data['h'] as int,
      ints('holes'),
      ints('mines'),
      const {},
      const {},
      null,
    );
    var shown = <int>{};
    for (final i in ints('open')) {
      shown = _open(s, shown, i);
    }
    return MineState(s.w, s.h, s.holes, s.mines, shown, const {}, null);
  }

  @override
  List<MineMove> legalMoves(MineState s) => [
    for (var i = 0; i < s.w * s.h; i++)
      for (var a = 0; a < 2; a++)
        if (apply(s, (cell: i, action: a)) != null) (cell: i, action: a),
  ];

  @override
  MineState? apply(MineState s, MineMove m) {
    final i = m.cell;
    if (s.boom != null ||
        i < 0 ||
        i >= s.w * s.h ||
        s.holes.contains(i) ||
        s.shown.contains(i))
      return null;
    if (m.action == 1) {
      final flags = {...s.flags};
      if (!flags.remove(i)) flags.add(i);
      return MineState(s.w, s.h, s.holes, s.mines, s.shown, flags, null);
    }
    if (m.action != 0 || s.flags.contains(i)) return null;
    if (s.mines.contains(i))
      return MineState(s.w, s.h, s.holes, s.mines, s.shown, s.flags, i);
    return MineState(
      s.w,
      s.h,
      s.holes,
      s.mines,
      _open(s, s.shown, i),
      s.flags,
      null,
    );
  }

  /// Every square without a mine is open; flags are optional.
  @override
  bool isSolved(MineState s) =>
      s.boom == null &&
      s.shown.length == s.safeTotal &&
      !s.shown.any(s.mines.contains);

  @override
  bool isLost(MineState s) => s.boom != null;

  @override
  Object encodeMove(MineMove m) => [m.cell, m.action];

  @override
  MineMove decodeMove(Object? json) {
    final l = json! as List;
    return (cell: l[0] as int, action: l[1] as int);
  }

  @override
  bool isMistake(
    MineState before,
    MineMove move,
    MineState after,
    List<MineMove> solution,
  ) =>
      after.boom != null ||
      (move.action == 1 &&
          !before.mines.contains(move.cell) &&
          after.flags.contains(move.cell));

  @override
  Hint<MineMove>? hint(
    MineState s,
    List<MineMove> solution,
    List<MineMove> history,
  ) {
    if (s.boom != null) return const Hint.undo();
    for (final f in s.flags) {
      if (!s.mines.contains(f)) return Hint.move((cell: f, action: 1));
    }
    for (final m in solution) {
      if (!s.shown.contains(m.cell)) return Hint.move(m);
    }
    return null;
  }
}
