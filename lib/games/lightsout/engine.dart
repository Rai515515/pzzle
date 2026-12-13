import '../../core/engine.dart';

class LampState {
  const LampState(
    this.w,
    this.h,
    this.diagonal,
    this.wrap,
    this.stones,
    this.lit,
  );
  final int w;
  final int h;
  final bool diagonal;
  final bool wrap;
  final Set<int> stones;
  final List<bool> lit;

  /// Lamps flipped by pressing [i].
  List<int> area(int i) {
    final steps = diagonal
        ? const [(0, 0), (1, 1), (-1, 1), (1, -1), (-1, -1)]
        : const [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)];
    final out = <int>[];
    for (final (dx, dy) in steps) {
      var x = i % w + dx;
      var y = i ~/ w + dy;
      if (wrap) {
        x %= w;
        y %= h;
      }
      if (x >= 0 && x < w && y >= 0 && y < h) out.add(y * w + x);
    }
    return out;
  }
}

/// A move is the pressed lamp.
class LampEngine extends PuzzleEngine<LampState, int> {
  const LampEngine();

  @override
  LampState load(Map<String, dynamic> data) {
    final rows = (data['grid'] as List).cast<String>();
    final text = rows.join();
    return LampState(
      rows.first.length,
      rows.length,
      data['shape'] == 'x',
      data['wrap'] == true,
      {
        for (var i = 0; i < text.length; i++)
          if (text[i] == 'a' || text[i] == 'b') i,
      },
      List.unmodifiable([
        for (var i = 0; i < text.length; i++) text[i] == '1' || text[i] == 'b',
      ]),
    );
  }

  @override
  List<int> legalMoves(LampState s) => [
    for (var i = 0; i < s.lit.length; i++)
      if (!s.stones.contains(i)) i,
  ];

  @override
  LampState? apply(LampState s, int move) {
    if (move < 0 || move >= s.lit.length || s.stones.contains(move))
      return null;
    final lit = List.of(s.lit);
    for (final i in s.area(move)) {
      lit[i] = !lit[i];
    }
    return LampState(
      s.w,
      s.h,
      s.diagonal,
      s.wrap,
      s.stones,
      List.unmodifiable(lit),
    );
  }

  @override
  bool isSolved(LampState s) => !s.lit.contains(true);

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;

  /// Presses commute, so what is left is the solution XOR the presses made.
  @override
  Hint<int>? hint(LampState s, List<int> solution, List<int> history) {
    final owed = {...solution};
    for (final m in history) {
      if (!owed.remove(m)) owed.add(m);
    }
    return owed.isEmpty ? null : Hint.move(owed.first);
  }
}
