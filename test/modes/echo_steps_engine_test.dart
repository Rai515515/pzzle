import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/modes/echo_steps/echo_steps_engine.dart';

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
}
