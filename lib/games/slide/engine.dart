import '../../core/engine.dart';
import '../../core/search.dart';

class SlideState {
  const SlideState(this.w, this.h, this.tiles);
  final int w;
  final int h;

  /// Row by row; 0 is the gap.
  final List<int> tiles;

  int get gap => tiles.indexOf(0);
  bool beside(int a, int b) =>
      ((a % w) - (b % w)).abs() + ((a ~/ w) - (b ~/ w)).abs() == 1;
}

/// A move is the cell of the tile pushed into the gap.
class SlideEngine extends PuzzleEngine<SlideState, int> {
  const SlideEngine();

  @override
  SlideState load(Map<String, dynamic> data) => SlideState(
    data['w'] as int,
    data['h'] as int,
    List<int>.unmodifiable((data['tiles'] as List).cast<int>()),
  );

  @override
  List<int> legalMoves(SlideState s) => [
    for (var i = 0; i < s.tiles.length; i++)
      if (s.beside(i, s.gap)) i,
  ];

  @override
  SlideState? apply(SlideState s, int move) {
    if (move < 0 || move >= s.tiles.length || !s.beside(move, s.gap)) {
      return null;
    }
    final tiles = List.of(s.tiles);
    tiles[s.gap] = tiles[move];
    tiles[move] = 0;
    return SlideState(s.w, s.h, List.unmodifiable(tiles));
  }

  @override
  bool isSolved(SlideState s) {
    for (var i = 0; i < s.tiles.length; i++) {
      if (s.tiles[i] != (i + 1) % s.tiles.length) return false;
    }
    return true;
  }

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;

  @override
  Hint<int>? hint(SlideState s, List<int> solution, List<int> history) =>
      searchHint(this, s, (t) => t.tiles.join(','));
}
