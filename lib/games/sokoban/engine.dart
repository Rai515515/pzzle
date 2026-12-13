import '../../core/engine.dart';

class SokoState {
  const SokoState(
    this.w,
    this.h,
    this.walls,
    this.goals,
    this.boxes,
    this.player,
    this.facing,
  );
  final int w;
  final int h;
  final Set<int> walls;
  final Set<int> goals;
  final Set<int> boxes;
  final int player;
  final int facing;
}

/// 0 up, 1 right, 2 down, 3 left.
class SokoEngine extends PuzzleEngine<SokoState, int> {
  const SokoEngine();
  static const dx = [0, 1, 0, -1];
  static const dy = [-1, 0, 1, 0];

  @override
  SokoState load(Map<String, dynamic> data) {
    final rows = (data['map'] as List).cast<String>();
    final w = rows.first.length;
    final walls = <int>{}, goals = <int>{}, boxes = <int>{};
    var player = -1;
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < w; x++) {
        final c = rows[y][x];
        final i = y * w + x;
        if (c == '#') walls.add(i);
        if (c == '.' || c == '*' || c == '+') goals.add(i);
        if (c == r'$' || c == '*') boxes.add(i);
        if (c == '@' || c == '+') player = i;
      }
    }
    return SokoState(w, rows.length, walls, goals, boxes, player, 2);
  }

  int? _step(SokoState s, int from, int d) {
    final x = from % s.w + dx[d];
    final y = from ~/ s.w + dy[d];
    if (x < 0 || y < 0 || x >= s.w || y >= s.h) return null;
    final to = y * s.w + x;
    return s.walls.contains(to) ? null : to;
  }

  @override
  List<int> legalMoves(SokoState s) => [
    for (var d = 0; d < 4; d++)
      if (apply(s, d) != null) d,
  ];

  @override
  SokoState? apply(SokoState s, int move) {
    if (move < 0 || move > 3) return null;
    final to = _step(s, s.player, move);
    if (to == null) return null;
    var boxes = s.boxes;
    if (boxes.contains(to)) {
      final beyond = _step(s, to, move);
      if (beyond == null || boxes.contains(beyond)) return null;
      boxes = {...boxes}
        ..remove(to)
        ..add(beyond);
    }
    return SokoState(s.w, s.h, s.walls, s.goals, boxes, to, move);
  }

  @override
  bool isSolved(SokoState s) => s.boxes.every(s.goals.contains);

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;
}
