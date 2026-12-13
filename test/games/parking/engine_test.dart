import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/parking/engine.dart';

void main() {
  const engine = LotEngine();
  final start = engine.load({
    'w': 4,
    'h': 3,
    'exit': 1,
    'cars': [
      [0, 1, 2, 'h'],
      [2, 0, 2, 'v'],
    ],
    'walls': [
      [3, 2],
    ],
  });

  test('cars cannot overlap, jump, leave the lot or move sideways', () {
    expect(engine.apply(start, (car: 0, by: 1)), isNull, reason: 'blocked');
    expect(engine.apply(start, (car: 0, by: -1)), isNull, reason: 'edge');
    expect(engine.apply(start, (car: 1, by: -1)), isNull, reason: 'edge');
    expect(engine.apply(start, (car: 1, by: 0)), isNull);
  });

  test('clearing the way and driving to the gate wins', () {
    final cleared = engine.apply(start, (car: 1, by: 1));
    expect(cleared, isNotNull);
    expect(
      engine.apply(cleared!, (car: 0, by: 2)),
      isNull,
      reason: 'the blocker still covers the row',
    );
    final open = engine.load({
      'w': 4,
      'h': 3,
      'exit': 1,
      'cars': [
        [0, 1, 2, 'h'],
      ],
    });
    expect(engine.isSolved(engine.apply(open, (car: 0, by: 2))!), isTrue);
  });
}
