import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/reverse_domino/reverse_domino_engine.dart';

void main() {
  test('a placed plain domino falls in the selected push direction', () {
    final engine = ReverseDominoEngine({
      'id': 1,
      'w': 5,
      'h': 5,
      'grid': ['#####', '#...#', '#...#', '#...#', '#####'],
      'plain': 1,
      'split': 0,
      'pattern': [
        {'x': 2, 'y': 2, 'dir': 'right'},
      ],
    });
    var state = engine.input(engine.initial(), 'place:12')!;
    state = engine.input(state, 'swipe_right')!;
    expect(state.fallen, {12: 'right'});
    expect(state.won, isTrue);
  });

  test('split pieces push both perpendicular neighbours', () {
    final engine = ReverseDominoEngine({
      'id': 2,
      'w': 5,
      'h': 5,
      'grid': ['#####', '#...#', '#...#', '#...#', '#####'],
      'plain': 0,
      'split': 3,
      'pattern': <Map<String, dynamic>>[],
    });
    var state = engine.initial();
    for (final cell in [12, 7, 17]) {
      state = engine.input(state, 'place:$cell')!;
    }
    state = engine.input(state, 'select:12')!;
    state = engine.input(state, 'swipe_right')!;
    expect(state.fallen.keys.toSet(), {12, 7, 17});
  });

  test(
    'a wrong one-time push is terminal and can only be retried after reset',
    () {
      final engine = ReverseDominoEngine({
        'id': 3,
        'w': 5,
        'h': 5,
        'grid': ['#####', '#...#', '#...#', '#...#', '#####'],
        'plain': 1,
        'split': 0,
        'pattern': [
          {'x': 2, 'y': 2, 'dir': 'right'},
        ],
      });
      var state = engine.input(engine.initial(), 'place:12')!;
      state = engine.input(state, 'swipe_left')!;
      expect(state.won, isFalse);
      expect(state.didPush, isTrue);
      expect(engine.input(state, 'place:13'), isNull);
    },
  );
}
