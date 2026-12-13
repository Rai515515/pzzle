import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/flow/engine.dart';

void main() {
  const engine = FlowEngine();
  final start = engine.load({
    'w': 3,
    'h': 2,
    'pairs': [
      [0, 2],
      [3, 5],
    ],
  });

  test('broken, jumping and foreign-dot paths are refused', () {
    expect(engine.apply(start, (colour: 0, cells: [0, 2])), isNull);
    expect(engine.apply(start, (colour: 0, cells: [0, 3, 4, 5, 2])), isNull);
    expect(engine.apply(start, (colour: 0, cells: [0, 1])), isNull);
    expect(engine.apply(start, (colour: 0, cells: const [])), isNull);
  });

  test('all pairs joined and all squares used wins', () {
    final one = engine.apply(start, (colour: 0, cells: [2, 1, 0]))!;
    expect(engine.isSolved(one), isFalse);
    expect(
      engine.apply(one, (colour: 0, cells: [0, 1, 2])),
      isNull,
      reason: 'same path',
    );
    expect(
      engine.isSolved(engine.apply(one, (colour: 1, cells: [3, 4, 5]))!),
      isTrue,
    );
  });

  test('a crossing path cuts the older one', () {
    final one = engine.apply(start, (colour: 0, cells: [0, 1, 2]))!;
    final two = engine.apply(one, (colour: 1, cells: [3, 4, 5]))!;
    final rerouted = engine.apply(two, (colour: 0, cells: [0, 1, 4, 5]));
    expect(rerouted, isNull, reason: 'may not pass through a foreign dot');
    final cut = engine.apply(two, (colour: 0, cells: const []))!;
    expect(cut.paths[0], isEmpty);
    expect(cut.paths[1], [3, 4, 5]);
  });
}
