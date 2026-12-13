import 'dart:collection';

import '../../lib/archive/modes/inkblot/inkblot_engine.dart';

int? solveInkblot(Map<String, dynamic> level) {
  final engine = InkblotEngine(level);
  final initial = engine.initial();
  final queue = Queue<(InkblotState, int)>()..add((initial, 0));
  final seen = <String>{_key(initial)};
  while (queue.isNotEmpty) {
    final (state, depth) = queue.removeFirst();
    if (state.won) return depth;
    if (state.lost) continue;
    for (var index = 0; index < state.remaining.length; index++) {
      for (var cell = 0; cell < engine.width * engine.height; cell++) {
        final next = engine.drop(state, cell, index);
        if (next == null) continue;
        final key = _key(next);
        if (seen.add(key)) queue.add((next, depth + 1));
      }
    }
  }
  return null;
}

String _key(InkblotState s) => '${s.inked.toList()..sort()}|${s.remaining}';
