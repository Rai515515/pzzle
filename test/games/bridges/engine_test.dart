import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/bridges/engine.dart';

void main() {
  const engine = BridgeEngine();
  final start = engine.load({
    'w': 3,
    'h': 3,
    'islands': [
      [1, 0, 1],
      [0, 1, 1],
      [2, 1, 2],
      [1, 2, 1],
      [2, 2, 1],
    ],
  });

  test('unknown pairs, three bridges and crossings are refused', () {
    expect(engine.apply(start, (a: 0, b: 4, count: 1)), isNull);
    expect(engine.apply(start, (a: 0, b: 3, count: 3)), isNull);
    final across = engine.apply(start, (a: 1, b: 2, count: 1))!;
    expect(engine.apply(across, (a: 0, b: 3, count: 1)), isNull);
  });

  test('matching numbers must also be one network', () {
    final apart = engine.load({
      'w': 3,
      'h': 3,
      'islands': [
        [0, 0, 1],
        [2, 0, 1],
        [0, 2, 1],
        [2, 2, 1],
      ],
    });
    final two = engine.apply(engine.apply(apart, (a: 0, b: 1, count: 1))!, (
      a: 2,
      b: 3,
      count: 1,
    ))!;
    expect(engine.isSolved(two), isFalse);
  });
}
