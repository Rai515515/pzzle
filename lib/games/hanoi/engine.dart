import '../../core/engine.dart';
import '../../core/search.dart';

class TowerState {
  const TowerState(this.pegs, this.goal);

  /// Disc sizes on each peg, bottom first.
  final List<List<int>> pegs;
  final int goal;

  int get discs => pegs.fold(0, (n, p) => n + p.length);
}

typedef TowerMove = ({int from, int to});

class TowerEngine extends PuzzleEngine<TowerState, TowerMove> {
  const TowerEngine();

  @override
  TowerState load(Map<String, dynamic> data) => TowerState([
    for (final p in data['pegs'] as List)
      List<int>.unmodifiable((p as List).cast<int>()),
  ], data['goal'] as int);

  @override
  List<TowerMove> legalMoves(TowerState s) => [
    for (var a = 0; a < s.pegs.length; a++)
      for (var b = 0; b < s.pegs.length; b++)
        if (_fits(s, a, b)) (from: a, to: b),
  ];

  bool _fits(TowerState s, int a, int b) =>
      a != b &&
      a >= 0 &&
      b >= 0 &&
      a < s.pegs.length &&
      b < s.pegs.length &&
      s.pegs[a].isNotEmpty &&
      (s.pegs[b].isEmpty || s.pegs[b].last > s.pegs[a].last);

  @override
  TowerState? apply(TowerState s, TowerMove move) {
    if (!_fits(s, move.from, move.to)) return null;
    final pegs = [for (final p in s.pegs) List.of(p)];
    pegs[move.to].add(pegs[move.from].removeLast());
    return TowerState(pegs, s.goal);
  }

  @override
  bool isSolved(TowerState s) => s.pegs[s.goal].length == s.discs;

  @override
  Object encodeMove(TowerMove move) => [move.from, move.to];

  @override
  TowerMove decodeMove(Object? json) {
    final list = (json! as List).cast<int>();
    return (from: list[0], to: list[1]);
  }

  @override
  Hint<TowerMove>? hint(
    TowerState s,
    List<TowerMove> solution,
    List<TowerMove> history,
  ) => searchHint(this, s, (t) => t.pegs.map((p) => p.join()).join('|'));
}
