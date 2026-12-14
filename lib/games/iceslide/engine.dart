import '../../core/engine.dart';
import '../../core/search.dart';

class IceState {
  const IceState(
    this.w,
    this.h,
    this.rocks,
    this.sand,
    this.exits,
    this.pucks,
    this.gems,
  );
  final int w;
  final int h;
  final Set<int> rocks;
  final Set<int> sand;

  /// The exit of each puck, in puck order.
  final List<int> exits;
  final List<int> pucks;

  /// Gems not yet collected.
  final Set<int> gems;
}

/// A move is puck * 4 + direction (up, right, down, left).
class IceEngine extends PuzzleEngine<IceState, int> {
  const IceEngine();

  static const steps = [(0, -1), (1, 0), (0, 1), (-1, 0)];

  @override
  IceState load(Map<String, dynamic> data) {
    final rows = (data['rows'] as List).cast<String>();
    final text = rows.join();
    Set<int> all(String c) => {
      for (var i = 0; i < text.length; i++)
        if (text[i] == c) i,
    };
    final two = text.contains('Q');
    return IceState(
      rows.first.length,
      rows.length,
      all('#'),
      all('s'),
      [text.indexOf('X'), if (two) text.indexOf('Y')],
      [text.indexOf('P'), if (two) text.indexOf('Q')],
      all('*'),
    );
  }

  @override
  List<int> legalMoves(IceState s) => [
    for (var m = 0; m < s.pucks.length * 4; m++)
      if (apply(s, m) != null) m,
  ];

  @override
  IceState? apply(IceState s, int move) {
    if (move < 0 || move >= s.pucks.length * 4) return null;
    final puck = move ~/ 4;
    final (dx, dy) = steps[move % 4];
    var at = s.pucks[puck];
    final gems = Set.of(s.gems);
    while (true) {
      final x = at % s.w + dx, y = at ~/ s.w + dy;
      if (x < 0 || y < 0 || x >= s.w || y >= s.h) break;
      final next = y * s.w + x;
      if (s.rocks.contains(next) || s.pucks.contains(next)) break;
      at = next;
      gems.remove(at);
      if (s.sand.contains(at)) break;
    }
    if (at == s.pucks[puck]) return null;
    final pucks = List.of(s.pucks)..[puck] = at;
    return IceState(s.w, s.h, s.rocks, s.sand, s.exits, pucks, gems);
  }

  @override
  bool isSolved(IceState s) {
    if (s.gems.isNotEmpty) return false;
    for (var i = 0; i < s.pucks.length; i++) {
      if (s.pucks[i] != s.exits[i]) return false;
    }
    return true;
  }

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;

  @override
  Hint<int>? hint(IceState s, List<int> solution, List<int> history) =>
      searchHint(this, s, (t) => '${t.pucks.join(',')}|${t.gems.join(',')}');
}
