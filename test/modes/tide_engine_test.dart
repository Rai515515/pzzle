import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/modes/tide/tide_engine.dart';

void main() {
  final level = <String, dynamic>{
    'id': 1,
    'w': 4,
    'h': 1,
    'grid': ['P..E'],
    'heights': ['0123'],
    'riseEvery': 2,
  };

  test('moves forward, raises water, and wins at the exit', () {
    final engine = TideEngine(level);
    var state = engine.initial();
    state = engine.move(state, 'right')!;
    expect(state.player, 1);
    state = engine.move(state, 'right')!;
    expect(state.water, 1);
    state = engine.move(state, 'right')!;
    expect(state.won, isTrue);
  });

  test('rejects climbs greater than one and loses to rising water', () {
    final steep = TideEngine({
      ...level,
      'heights': ['0233'],
    });
    expect(steep.move(steep.initial(), 'right'), isNull);
    final low = TideEngine({
      ...level,
      'heights': ['0003'],
      'riseEvery': 1,
    });
    final first = low.move(low.initial(), 'right')!;
    expect(first.lost, isTrue);
  });
}
