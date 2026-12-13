import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/lag/lag_engine.dart';

void main() {
  test('first two turns wait, then the oldest input executes', () {
    final engine = LagEngine({
      'id': 1,
      'w': 4,
      'h': 1,
      'grid': ['P..E'],
      'guards': <Map<String, dynamic>>[],
    });
    var state = engine.initial();
    state = engine.input(state, 'right')!;
    expect(state.player, 0);
    state = engine.input(state, 'wait')!;
    expect(state.player, 0);
    state = engine.input(state, 'wait')!;
    expect(state.player, 1);
  });

  test('walls stop delayed moves and spikes are up on even turns', () {
    final wall = LagEngine({
      'id': 2,
      'w': 3,
      'h': 1,
      'grid': ['P#E'],
      'guards': <Map<String, dynamic>>[],
    });
    var state = wall.initial();
    for (var i = 0; i < 3; i++) {
      state = wall.input(state, 'right')!;
    }
    expect(state.player, 0);
    final spike = LagEngine({
      'id': 3,
      'w': 3,
      'h': 1,
      'grid': ['P^E'],
      'guards': <Map<String, dynamic>>[],
    });
    state = spike.initial();
    state = spike.input(state, 'right')!;
    state = spike.input(state, 'wait')!;
    state = spike.input(state, 'wait')!;
    state = spike.input(state, 'wait')!;
    expect(state.lost, isTrue);
  });
}
