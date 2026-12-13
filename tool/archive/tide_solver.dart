import 'dart:collection';

import '../../lib/archive/modes/tide/tide_engine.dart';

int? solveTide(Map<String, dynamic> level) {
  final engine = TideEngine(level);
  final start = engine.initial();
  final queue = Queue<TideState>()..add(start);
  final distance = <String, int>{_key(start, engine.riseEvery): 0};
  const directions = ['up', 'down', 'left', 'right'];
  while (queue.isNotEmpty) {
    final state = queue.removeFirst();
    final steps = distance[_key(state, engine.riseEvery)]!;
    if (state.won) return steps;
    for (final direction in directions) {
      final next = engine.move(state, direction);
      if (next == null || next.lost) continue;
      final key = _key(next, engine.riseEvery);
      if (distance.containsKey(key)) continue;
      distance[key] = steps + 1;
      queue.add(next);
    }
  }
  return null;
}

String _key(TideState state, int riseEvery) =>
    '${state.player}|${state.crates.toList()..sort()}|${state.water}|${state.moves % riseEvery}';
