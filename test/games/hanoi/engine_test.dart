import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/hanoi/engine.dart';

void main() {
  const engine = TowerEngine();
  final start = engine.load({
    'goal': 2,
    'pegs': [
      [2],
      [1],
      <int>[],
    ],
  });

  test('a big disc never lands on a small one', () {
    expect(engine.apply(start, (from: 0, to: 1)), isNull);
    expect(engine.apply(start, (from: 2, to: 0)), isNull);
    expect(engine.apply(start, (from: 0, to: 0)), isNull);
  });

  test('two moves finish the tower', () {
    final next = engine.apply(start, (from: 0, to: 2))!;
    expect(engine.isSolved(next), isFalse);
    expect(engine.isSolved(engine.apply(next, (from: 1, to: 2))!), isTrue);
  });
}
