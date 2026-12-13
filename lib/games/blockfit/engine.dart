import '../../core/engine.dart';

typedef Cell = (int, int);

class FitState {
  const FitState(
    this.w,
    this.h,
    this.board,
    this.pieces,
    this.rotate,
    this.placed,
  );
  final int w;
  final int h;
  final Set<int> board;

  /// Every orientation of each piece; index 0 is how it starts.
  final List<List<List<Cell>>> pieces;
  final bool rotate;

  /// Piece -> (origin cell, turn).
  final Map<int, (int, int)> placed;

  /// Cells covered by [piece] at (origin, turn), or null if it sticks out.
  Set<int>? footprint(int piece, int origin, int turn) {
    final out = <int>{};
    for (final (x, y) in pieces[piece][turn]) {
      final cx = origin % w + x, cy = origin ~/ w + y;
      final i = cy * w + cx;
      if (cx >= w || cy >= h || !board.contains(i)) return null;
      out.add(i);
    }
    return out;
  }

  int? pieceAt(int cell) {
    for (final e in placed.entries) {
      if (footprint(e.key, e.value.$1, e.value.$2)!.contains(cell))
        return e.key;
    }
    return null;
  }
}

/// origin -1 lifts the piece back to the tray.
typedef FitMove = ({int piece, int origin, int turn});

List<Cell> _normal(Iterable<Cell> cells) {
  var mx = 99, my = 99;
  for (final (x, y) in cells) {
    if (x < mx) mx = x;
    if (y < my) my = y;
  }
  return [for (final (x, y) in cells) (x - mx, y - my)]
    ..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
}

class FitEngine extends PuzzleEngine<FitState, FitMove> {
  const FitEngine();

  @override
  FitState load(Map<String, dynamic> data) {
    final rows = (data['board'] as List).cast<String>();
    final w = rows.first.length;
    final rotate = data['rotate'] == true;
    final pieces = <List<List<Cell>>>[];
    for (final p in data['pieces'] as List) {
      var current = _normal([
        for (final c in p as List) ((c as List)[0] as int, c[1] as int),
      ]);
      final turns = <List<Cell>>[];
      final seen = <String>{};
      for (var r = 0; r < (rotate ? 4 : 1); r++) {
        if (seen.add('$current')) turns.add(current);
        current = _normal([for (final (x, y) in current) (-y, x)]);
      }
      pieces.add(turns);
    }
    final board = {
      for (var i = 0; i < w * rows.length; i++)
        if (rows[i ~/ w][i % w] == '#') i,
    };
    return FitState(w, rows.length, board, pieces, rotate, const {});
  }

  @override
  List<FitMove> legalMoves(FitState s) => [
    for (var p = 0; p < s.pieces.length; p++) ...[
      if (s.placed.containsKey(p)) (piece: p, origin: -1, turn: 0),
      for (final o in s.board)
        for (var r = 0; r < s.pieces[p].length; r++)
          if (apply(s, (piece: p, origin: o, turn: r)) != null)
            (piece: p, origin: o, turn: r),
    ],
  ];

  @override
  FitState? apply(FitState s, FitMove m) {
    if (m.piece < 0 || m.piece >= s.pieces.length) return null;
    final placed = Map.of(s.placed);
    if (m.origin < 0) {
      if (placed.remove(m.piece) == null) return null;
    } else {
      if (m.turn < 0 ||
          m.turn >= s.pieces[m.piece].length ||
          placed[m.piece] == (m.origin, m.turn))
        return null;
      final cells = s.footprint(m.piece, m.origin, m.turn);
      if (cells == null) return null;
      for (final i in cells) {
        final other = s.pieceAt(i);
        if (other != null && other != m.piece) return null;
      }
      placed[m.piece] = (m.origin, m.turn);
    }
    return FitState(
      s.w,
      s.h,
      s.board,
      s.pieces,
      s.rotate,
      Map.unmodifiable(placed),
    );
  }

  /// Pieces never overlap, so covering the board area means it is full.
  @override
  bool isSolved(FitState s) {
    var covered = 0;
    for (final p in s.placed.keys) {
      covered += s.pieces[p].first.length;
    }
    return covered == s.board.length;
  }

  @override
  Object encodeMove(FitMove m) => [m.piece, m.origin, m.turn];

  @override
  FitMove decodeMove(Object? json) {
    final l = json! as List;
    return (piece: l[0] as int, origin: l[1] as int, turn: l[2] as int);
  }

  /// Identical pieces are interchangeable, so compare shapes on cells.
  @override
  Hint<FitMove>? hint(
    FitState s,
    List<FitMove> solution,
    List<FitMove> history,
  ) {
    String kind(int p) => ([for (final t in s.pieces[p]) '$t']..sort()).join();
    String key(int p, int o, int r) =>
        '${kind(p)} ${s.footprint(p, o, r)!.toList()..sort()}';
    final wanted = {
      for (final m in solution) key(m.piece, m.origin, m.turn): m,
    };
    final done = <String>{};
    for (final e in s.placed.entries) {
      final k = key(e.key, e.value.$1, e.value.$2);
      if (!wanted.containsKey(k))
        return Hint.move((piece: e.key, origin: -1, turn: 0));
      done.add(k);
    }
    for (final e in wanted.entries) {
      if (done.contains(e.key)) continue;
      final m = e.value;
      for (var p = 0; p < s.pieces.length; p++) {
        if (!s.placed.containsKey(p) && kind(p) == kind(m.piece)) {
          final turn = s.pieces[p].indexWhere(
            (t) => '$t' == '${s.pieces[m.piece][m.turn]}',
          );
          return Hint.move((piece: p, origin: m.origin, turn: turn));
        }
      }
    }
    return null;
  }
}
