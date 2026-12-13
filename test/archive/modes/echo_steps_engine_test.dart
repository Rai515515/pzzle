import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/echo_steps/echo_steps_engine.dart';

import '../../../tool/archive/echo_steps_solver.dart';

void main() {
  final level = <String, dynamic>{
    'id': 1,
    'w': 7,
    'h': 3,
    'grid': ['#######', '#P.aAE#', '#######'],
    'runs': 2,
    'T': 8,
  };

  test('a recorded echo holds its plate and opens the door', () {
    final engine = EchoStepsEngine(level);
    var state = engine.initial();
    state = engine.input(state, 'right')!;
    state = engine.input(state, 'right')!;
    state = engine.input(state, 'end_run')!;
    expect(state.run, 2);
    expect(engine.ghostPositions(state, 2), [10]);
    state = engine.input(state, 'right')!;
    state = engine.input(state, 'right')!;
    state = engine.input(state, 'right')!;
    expect(state.player, 11);
    state = engine.input(state, 'right')!;
    expect(state.won, isTrue);
  });

  test('using the final run without reaching the exit loses', () {
    final engine = EchoStepsEngine(level);
    var state = engine.initial();
    state = engine.input(state, 'end_run')!;
    state = engine.input(state, 'end_run')!;
    expect(state.lost, isTrue);
    expect(engine.input(state, 'right'), isNull);
  });

  test('a ghost stays put when its recorded step meets a closed door', () {
    final blocked = {
      ...level,
      'grid': ['#######', '#P.AE##', '#######'],
    };
    final engine = EchoStepsEngine(blocked);
    var state = engine.initial();
    state = engine.input(state, 'right')!;
    state = engine.input(state, 'right')!;
    state = engine.input(state, 'end_run')!;
    expect(engine.ghostPositions(state, 2), [9]);
  });

  test('blocked directions consume a tick and the solver matches full BFS', () {
    final engine = EchoStepsEngine(level);
    final blocked = engine.input(engine.initial(), 'up')!;
    expect(blocked.player, engine.start);
    expect(blocked.tick, 1);
    expect(blocked.currentPath, ['up']);
    expect(solveEchoSteps(level), _exhaustivePar(level));
  });
}

int? _exhaustivePar(Map<String, dynamic> raw) {
  final engine = EchoStepsEngine(raw);
  final initial = engine.initial();
  final queue = Queue<(EchoState, int)>()..add((initial, 0));
  final seen = <String>{_stateKey(initial)};
  while (queue.isNotEmpty) {
    final (state, depth) = queue.removeFirst();
    if (state.won) return depth;
    if (state.lost) continue;
    for (final action in const ['up', 'down', 'left', 'right', 'end_run']) {
      final next = engine.input(state, action);
      if (next != null && seen.add(_stateKey(next))) {
        queue.add((next, depth + 1));
      }
    }
  }
  return null;
}

String _stateKey(EchoState state) =>
    '${state.player}|${state.tick}|${state.run}|${state.currentPath.join(',')}|'
    '${state.ghostPaths.map((path) => path.join(',')).join(';')}|'
    '${state.won}|${state.lost}';
