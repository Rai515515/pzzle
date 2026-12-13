import 'dart:collection';

import '../../lib/archive/modes/migration/migration_engine.dart';

int? solveMigration(Map<String, dynamic> level) {
  final engine = MigrationEngine(level);
  final initial = engine.initial();
  final queue = Queue<(MigrationState, int)>()..add((initial, 0));
  final seen = <String>{_key(initial, engine.followers * engine.delay)};
  while (queue.isNotEmpty) {
    final (state, depth) = queue.removeFirst();
    if (state.won) return depth;
    if (state.lost) continue;
    for (final command in const ['up', 'down', 'left', 'right', 'land']) {
      final next = engine.input(state, command);
      if (next == null) continue;
      final key = _key(next, engine.followers * engine.delay);
      if (seen.add(key)) queue.add((next, depth + 1));
    }
  }
  return null;
}

String _key(MigrationState state, int trail) {
  final tail = state.path
      .skip((state.path.length - trail - 1).clamp(0, state.path.length))
      .join(',');
  final phase = state.moves < trail ? state.moves : trail;
  return '${state.leader}|$phase|$tail|${state.landed}|${state.won}|${state.lost}';
}
