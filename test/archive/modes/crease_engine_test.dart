import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/crease/crease_engine.dart';

void main() {
  test('two folds align a diagonal dot and matching target', () {
    final engine = CreaseEngine({
      'id': 1,
      'w': 2,
      'h': 2,
      'grid': ['r.', '.R'],
      'maxFolds': 4,
    });
    var state = engine.initial();
    state = engine.fold(state, 'v', 'left', 1)!;
    expect(state.won, isFalse);
    state = engine.fold(state, 'h', 'up', 1)!;
    expect(state.won, isTrue);
  });

  test('a fold cannot move a larger side over a smaller side', () {
    final engine = CreaseEngine({
      'id': 2,
      'w': 4,
      'h': 1,
      'grid': ['r..R'],
      'maxFolds': 3,
    });
    expect(engine.fold(engine.initial(), 'v', 'right', 1), isNull);
    expect(engine.fold(engine.initial(), 'v', 'left', 1), isNotNull);
  });

  test('par-based fold limit ends the puzzle after par plus two folds', () {
    final engine = CreaseEngine({
      'id': 3,
      'w': 4,
      'h': 4,
      'grid': ['r...', '....', '....', '....'],
      'par': 1,
    });
    var state = engine.initial();
    state = engine.fold(state, 'v', 'left', 1)!;
    expect(state.lost, isFalse);
    state = engine.fold(state, 'h', 'up', 1)!;
    expect(state.lost, isFalse);
    state = engine.fold(state, 'v', 'left', 1)!;
    expect(state.folds, 3);
    expect(state.lost, isTrue);
  });
}
