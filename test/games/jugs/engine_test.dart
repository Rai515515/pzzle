import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/jugs/engine.dart';

void main() {
  const engine = JugEngine();
  JugState load(bool tap) => engine.load({
    'caps': [3, 2],
    'fill': [3, 0],
    'goal': 1,
    'tap': tap,
  });

  test('pouring stops at the brim and wins with the remainder', () {
    final s = engine.apply(load(false), (from: 0, to: 1))!;
    expect(s.fill, [1, 2]);
    expect(engine.isSolved(s), isTrue);
  });

  test('without a tap there is no filling or emptying', () {
    expect(engine.apply(load(false), (from: -1, to: 1)), isNull);
    expect(engine.apply(load(false), (from: 0, to: -1)), isNull);
    expect(engine.apply(load(true), (from: -1, to: 1))!.fill, [3, 2]);
    expect(engine.apply(load(true), (from: -1, to: 0)), isNull);
  });
}
