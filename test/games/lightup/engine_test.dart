import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/lightup/engine.dart';

void main() {
  const engine = AkariEngine();
  final start = engine.load({
    'grid': ['..', '.1'],
  });

  test('posts and unknown values are refused', () {
    expect(engine.apply(start, (cell: 3, value: 1)), isNull);
    expect(engine.apply(start, (cell: 0, value: 5)), isNull);
  });

  test('facing bulbs conflict; a lit legal room wins', () {
    final two = engine.apply(engine.apply(start, (cell: 0, value: 1))!, (
      cell: 1,
      value: 1,
    ))!;
    expect(two.conflicts, containsAll([0, 1]));
    expect(engine.isSolved(two), isFalse);
    final crossed = engine.apply(engine.apply(start, (cell: 1, value: 1))!, (
      cell: 2,
      value: 1,
    ))!;
    expect(
      engine.isSolved(crossed),
      isFalse,
      reason: 'post allows one neighbour only',
    );
  });
}
