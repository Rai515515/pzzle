import 'dart:convert';

/// A hint is either one concrete next move or "undo, you left the path".
class Hint<M> {
  const Hint.move(M this.move);
  const Hint.undo() : move = null;
  final M? move;
  bool get isUndo => move == null;
}

/// Pure-Dart rules of one puzzle. States are immutable.
abstract class PuzzleEngine<S, M> {
  const PuzzleEngine();

  S load(Map<String, dynamic> data);
  List<M> legalMoves(S s);

  /// Returns the next state, or null when the move is illegal or changes nothing.
  S? apply(S s, M move);

  /// Rule check only. Never compare with a stored answer.
  bool isSolved(S s);
  bool isLost(S s) => false;

  Object encodeMove(M move);
  M decodeMove(Object? json);

  String moveKey(M move) => jsonEncode(encodeMove(move));
  bool sameMove(M a, M b) => moveKey(a) == moveKey(b);

  /// Affects stars only (logic games). Never affects winning.
  bool isMistake(S before, M move, S after, List<M> solution) => false;

  /// Default for move-sequence games: follow the solution while the player is
  /// still on it, otherwise ask for undo. Deduction games override this.
  Hint<M>? hint(S s, List<M> solution, List<M> history) {
    if (isSolved(s)) return null;
    if (history.length >= solution.length) return const Hint.undo();
    for (var i = 0; i < history.length; i++) {
      if (!sameMove(history[i], solution[i])) return const Hint.undo();
    }
    return Hint.move(solution[history.length]);
  }
}
