import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/modes/crease/crease_engine.dart';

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
}
