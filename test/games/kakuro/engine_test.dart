import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/kakuro/engine.dart';

void main() {
  const engine = KakuroEngine();
  final start = engine.load({
    'grid': ['###', '#..', '#..'],
    'clues': [
      [1, 3, 0],
      [2, 4, 0],
      [3, 0, 3],
      [6, 0, 4],
    ],
  });
  KakuroState fill(List<int> d) => [4, 5, 7, 8].asMap().entries.fold(
    start,
    (s, e) => engine.apply(s, (cell: e.value, digit: d[e.key]))!,
  );

  test('black squares and bad digits are refused', () {
    expect(engine.apply(start, (cell: 0, digit: 1)), isNull);
    expect(engine.apply(start, (cell: 4, digit: 10)), isNull);
  });

  test('sums and repeats are enforced', () {
    expect(engine.isSolved(fill([1, 2, 2, 2])), isFalse);
    expect(fill([2, 1, 1, 3]).conflicts, isEmpty);
    expect(engine.isSolved(fill([2, 1, 1, 3])), isTrue);
  });
}
