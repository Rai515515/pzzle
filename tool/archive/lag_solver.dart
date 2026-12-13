import 'dart:collection';

import '../../lib/archive/modes/lag/lag_engine.dart';

int? solveLag(Map<String, dynamic> level) {
  final engine = LagEngine(level);
  final queue = Queue<LagState>()..add(engine.initial());
  final distance = <String, int>{_key(engine.initial()): 0};
  const inputs = ['up', 'down', 'left', 'right', 'wait'];
  while (queue.isNotEmpty) {
    final state = queue.removeFirst();
    final steps = distance[_key(state)]!;
    if (state.won) return steps;
    for (final input in inputs) {
      final next = engine.input(state, input);
      if (next == null || next.lost) continue;
      final key = _key(next);
      if (distance.containsKey(key)) continue;
      distance[key] = steps + 1;
      queue.add(next);
    }
  }
  return null;
}

String _key(LagState state) =>
    '${state.player}|${state.pending}|${state.turn % 2}|${state.guardPhases}';
