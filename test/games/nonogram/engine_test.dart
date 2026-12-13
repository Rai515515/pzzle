import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/nonogram/engine.dart';

void main() {
  const engine = NonoEngine();
  final start = engine.load({
    'rows': [
      [1],
      [-1],
    ],
    'cols': [
      [2],
      <int>[],
    ],
  });

  test('bad cells, values and no-ops are refused', () {
    expect(engine.apply(start, (cell: 4, value: 1)), isNull);
    expect(engine.apply(start, (cell: 0, value: 3)), isNull);
    expect(engine.apply(start, (cell: 0, value: 0)), isNull);
  });

  test('clue matching handles smudges, order and crosses', () {
    expect(NonoState.satisfies([1, 1, 0, 1], [-1, 1]), isTrue);
    expect(NonoState.satisfies([1, 1, 0, 1], [1, 2]), isFalse);
    expect(NonoState.satisfies([2, 0], const []), isTrue);
  });

  test('win is judged by the clues alone', () {
    final one = engine.apply(start, (cell: 0, value: 1))!;
    expect(engine.isSolved(one), isFalse);
    expect(engine.isSolved(engine.apply(one, (cell: 2, value: 1))!), isTrue);
  });
}
