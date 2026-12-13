import '../../core/engine.dart';

/// Tile bits: 1 north, 2 east, 4 south, 8 west.
class PipeState {
  const PipeState(this.w, this.h, this.source, this.wrap, this.tiles);
  final int w;
  final int h;
  final int source;
  final bool wrap;
  final List<int> tiles;

  static int turn(int m) => ((m << 1) | (m >> 3)) & 15;

  int? neighbour(int i, int bit) {
    var x = i % w + (bit == 2 ? 1 : (bit == 8 ? -1 : 0));
    var y = i ~/ w + (bit == 4 ? 1 : (bit == 1 ? -1 : 0));
    if (wrap) {
      x %= w;
      y %= h;
    }
    return x < 0 || y < 0 || x >= w || y >= h ? null : y * w + x;
  }

  static int back(int bit) => bit < 4 ? bit * 4 : bit ~/ 4;

  /// True when the opening [bit] of tile [i] meets an opening.
  bool joined(int i, int bit) {
    final j = neighbour(i, bit);
    return tiles[i] & bit != 0 && j != null && tiles[j] & back(bit) != 0;
  }

  Set<int> get wet {
    final seen = {source};
    final stack = [source];
    while (stack.isNotEmpty) {
      final i = stack.removeLast();
      for (var bit = 1; bit <= 8; bit *= 2) {
        if (joined(i, bit) && seen.add(neighbour(i, bit)!))
          stack.add(neighbour(i, bit)!);
      }
    }
    return seen;
  }
}

/// A move turns one tile a quarter clockwise.
class PipeEngine extends PuzzleEngine<PipeState, int> {
  const PipeEngine();

  @override
  PipeState load(Map<String, dynamic> data) => PipeState(
    data['w'] as int,
    data['h'] as int,
    data['source'] as int,
    data['wrap'] == true,
    List.unmodifiable((data['tiles'] as List).cast<int>()),
  );

  @override
  List<int> legalMoves(PipeState s) => [
    for (var i = 0; i < s.tiles.length; i++)
      if (PipeState.turn(s.tiles[i]) != s.tiles[i]) i,
  ];

  @override
  PipeState? apply(PipeState s, int move) {
    if (move < 0 ||
        move >= s.tiles.length ||
        PipeState.turn(s.tiles[move]) == s.tiles[move])
      return null;
    final tiles = List.of(s.tiles)..[move] = PipeState.turn(s.tiles[move]);
    return PipeState(s.w, s.h, s.source, s.wrap, List.unmodifiable(tiles));
  }

  /// No opening leaks and every tile holds water.
  @override
  bool isSolved(PipeState s) {
    for (var i = 0; i < s.tiles.length; i++) {
      for (var bit = 1; bit <= 8; bit *= 2) {
        if (s.tiles[i] & bit != 0 && !s.joined(i, bit)) return false;
      }
    }
    return s.wet.length == s.tiles.length;
  }

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;

  /// Compares turns made against turns owed, per tile.
  @override
  Hint<int>? hint(PipeState s, List<int> solution, List<int> history) {
    int count(List<int> moves, int i) => moves.where((m) => m == i).length;
    for (var i = 0; i < s.tiles.length; i++) {
      var period = 1;
      for (
        var m = PipeState.turn(s.tiles[i]);
        m != s.tiles[i];
        m = PipeState.turn(m)
      ) {
        period++;
      }
      if ((count(solution, i) - count(history, i)) % period != 0)
        return Hint.move(i);
    }
    return null;
  }
}
