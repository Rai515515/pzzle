import 'dart:collection';

import '../../lib/archive/modes/echo_steps/echo_steps_engine.dart';

int? solveEchoSteps(Map<String, dynamic> level) {
  final engine = EchoStepsEngine(level);
  final initial = engine.initial();
  final open = SplayTreeMap<int, Queue<(EchoState, int)>>();
  final initialKey = _key(initial);
  open.putIfAbsent(_heuristic(initial, engine), Queue.new).add((initial, 0));
  final distance = <String, int>{initialKey: 0};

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

  // A globally blocked direction is still a legal tick and is a recorded
  // no-op. Keep one such representative so timing solutions remain complete
  // without duplicating every equivalent blocked direction.
  final actions = [...useful];
  final blocked = directions.where((direction) => !useful.contains(direction));
  if (blocked.isNotEmpty) actions.add(blocked.first);

  while (open.isNotEmpty) {
    final priority = open.firstKey()!;
    final bucket = open[priority]!;
    final (state, steps) = bucket.removeFirst();
    if (bucket.isEmpty) open.remove(priority);
    final stateKey = _key(state);
    if (distance[stateKey] != steps) continue;
    if (state.won) return steps;
    if (state.lost) continue;

    for (final command in [...actions, 'end_run']) {
      final next = engine.input(state, command);
      if (next == null) continue;
      final key = _key(next);
      final nextDistance = steps + 1;
      if (nextDistance >= (distance[key] ?? (1 << 30))) continue;
      distance[key] = nextDistance;
      final estimate = nextDistance + _heuristic(next, engine);
      open.putIfAbsent(estimate, Queue.new).add((next, nextDistance));
    }
  }
  return null;
}

int _heuristic(EchoState state, EchoStepsEngine engine) {
  int distanceFrom(int cell) =>
      (cell % engine.width - engine.exit % engine.width).abs() +
      (cell ~/ engine.width - engine.exit ~/ engine.width).abs();
  final current = distanceFrom(state.player);
  if (state.run >= engine.runs) return current;
  final fromStart = distanceFrom(engine.start);
  return current < fromStart ? current : fromStart;
}

String _key(EchoState s) =>
    '${s.player}|${s.tick}|${s.run}|${s.currentPath.join(',')}|'
    '${s.ghostPaths.map((p) => p.join(',')).join(';')}|${s.won}|${s.lost}';
