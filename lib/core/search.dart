import 'engine.dart';

/// Breadth-first search for a shortest way to the goal from [start].
/// Null when the goal cannot be reached (or lies past [limit] states).
List<M>? shortestPath<S, M>(
  PuzzleEngine<S, M> engine,
  S start,
  Object Function(S) key, {
  int limit = 200000,
}) {
  if (engine.isSolved(start)) return <M>[];
  final seen = <Object>{key(start)};
  var frontier = [(start, <M>[])];
  while (frontier.isNotEmpty && seen.length < limit) {
    final next = <(S, List<M>)>[];
    for (final (state, path) in frontier) {
      for (final move in engine.legalMoves(state)) {
        final after = engine.apply(state, move);
        if (after == null || !seen.add(key(after))) continue;
        final walked = [...path, move];
        if (engine.isSolved(after)) return walked;
        next.add((after, walked));
      }
    }
    frontier = next;
  }
  return null;
}

/// A hint from wherever the player is, or "undo" when the goal is cut off.
Hint<M>? searchHint<S, M>(
  PuzzleEngine<S, M> engine,
  S state,
  Object Function(S) key,
) {
  if (engine.isSolved(state)) return null;
  final path = shortestPath(engine, state, key);
  return path == null ? const Hint.undo() : Hint.move(path.first);
}
