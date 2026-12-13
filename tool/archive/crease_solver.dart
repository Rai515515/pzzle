import 'dart:collection';

import '../../lib/archive/modes/crease/crease_engine.dart';

int? solveCrease(Map<String, dynamic> level) {
  final engine = CreaseEngine(level);
  final initial = engine.initial();
  final queue = Queue<(CreaseState, int)>()..add((initial, 0));
  final seen = <String>{_key(initial)};
  while (queue.isNotEmpty) {
    final (state, depth) = queue.removeFirst();
    if (state.won) return depth;
    if (state.lost) continue;
    final actions = <(String, String, int)>[];
    for (var line = 1; line < state.width; line++) {
      actions.add(('v', 'left', line));
      actions.add(('v', 'right', line));
    }
    for (var line = 1; line < state.height; line++) {
      actions.add(('h', 'up', line));
      actions.add(('h', 'down', line));
    }
    for (final (axis, side, line) in actions) {
      final next = engine.fold(state, axis, side, line);
      if (next == null) continue;
      final key = _key(next);
      if (seen.add(key)) queue.add((next, depth + 1));
    }
  }
  return null;
}

String _key(CreaseState s) =>
    '${s.width}x${s.height}:${s.cells.map((c) => c.join()).join('|')}';
