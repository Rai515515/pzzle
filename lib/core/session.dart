import 'engine.dart';

/// One attempt at one board: history, undo, redo, reset and star bookkeeping.
class Session<S, M> {
  Session(this.engine, Map<String, dynamic> data, List<Object?> solution)
    : initial = engine.load(data),
      solution = [for (final m in solution) engine.decodeMove(m)] {
    _states = [initial];
  }

  final PuzzleEngine<S, M> engine;
  final S initial;
  final List<M> solution;
  late List<S> _states;
  final List<M> _moves = [];
  final List<(M, S)> _redo = [];
  int hintsUsed = 0;
  int mistakes = 0;

  S get state => _states.last;
  List<M> get history => List.unmodifiable(_moves);
  int get moveCount => _moves.length;
  bool get solved => engine.isSolved(state);
  bool get lost => !solved && engine.isLost(state);
  bool get canUndo => _moves.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  /// Replays a saved attempt, stopping quietly at anything no longer legal.
  void restore(List<Object?> moves, int savedMistakes) {
    reset();
    for (final m in moves) {
      try {
        if (!play(engine.decodeMove(m))) break;
      } on Object {
        break;
      }
    }
    mistakes = savedMistakes;
  }

  List<Object> get encodedHistory => [for (final m in _moves) engine.encodeMove(m)];

  bool play(M move) {
    if (solved || lost) return false;
    final before = state;
    final next = engine.apply(before, move);
    if (next == null) return false;
    if (engine.isMistake(before, move, next, solution)) mistakes++;
    _states.add(next);
    _moves.add(move);
    _redo.clear();
    return true;
  }

  void undo() {
    if (!canUndo) return;
    _redo.add((_moves.removeLast(), _states.removeLast()));
  }

  void redo() {
    if (!canRedo) return;
    final (move, next) = _redo.removeLast();
    _moves.add(move);
    _states.add(next);
  }

  void reset() {
    _states = [initial];
    _moves.clear();
    _redo.clear();
  }

  Hint<M>? hint() => engine.hint(state, solution, history);
}
