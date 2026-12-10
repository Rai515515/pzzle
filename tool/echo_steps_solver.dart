import 'dart:collection';

import '../lib/modes/echo_steps/echo_steps_engine.dart';

int? solveEchoSteps(Map<String, dynamic> level) {
  final engine = EchoStepsEngine(level);
  final initial = engine.initial();
  final queue = Queue<(EchoState, int)>()..add((initial, 0));
  final seen = <String>{_key(initial)};
  const directions = ['up', 'down', 'left', 'right'];
  final useful = directions.where((direction) {
    final delta = switch (direction) {
      'up' => -engine.width,
      'down' => engine.width,
      'left' => -1,
      _ => 1,
    };
    for (var cell = 0; cell < engine.width * engine.height; cell++) {
      final x = cell % engine.width;
      final target = cell + delta;
      if ((direction == 'left' && x == 0) ||
          (direction == 'right' && x == engine.width - 1) ||
          target < 0 ||
          target >= engine.width * engine.height)
        continue;
      final from = engine.grid[cell ~/ engine.width][x];
      final to = engine.grid[target ~/ engine.width][target % engine.width];
      if (from != '#' && to != '#') return true;
    }
    return false;
  }).toList();
  while (queue.isNotEmpty) {
    final (state, distance) = queue.removeFirst();
    if (state.won) return distance;
    if (state.lost) continue;
    for (final command in [...useful, 'end_run']) {
      final next = engine.input(state, command);
      if (next == null) continue;
      final key = _key(next);
      if (seen.add(key)) queue.add((next, distance + 1));
    }
  }
  return null;
}

String _key(EchoState s) =>
    '${s.player}|${s.tick}|${s.run}|${s.currentPath.join(',')}|'
    '${s.ghostPaths.map((p) => p.join(',')).join(';')}|${s.won}|${s.lost}';
