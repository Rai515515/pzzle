import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/queens/engine.dart';

void main() {
  const engine = QueenEngine();
  final start = engine.load({
    'stars': 1,
    'regions': ['AABB', 'AABB', 'CCDD', 'CCDD'],
    'blots': [0],
  });
  QueenState crowns(List<int> at) =>
      at.fold(start, (s, c) => engine.apply(s, (cell: c, value: 1))!);

  test('blots and off-board cells are refused', () {
    expect(engine.apply(start, (cell: 0, value: 1)), isNull);
    expect(engine.apply(start, (cell: 16, value: 1)), isNull);
    expect(engine.apply(start, (cell: 1, value: 0)), isNull);
  });

  test('touching crowns conflict', () {
    expect(crowns([1, 6]).conflicts, containsAll([1, 6]));
  });

  test('one per row, column and region without touching wins', () {
    expect(engine.isSolved(crowns([1, 7, 8, 14])), isTrue);
    expect(
      engine.isSolved(crowns([2, 4, 11, 13])),
      isTrue,
      reason: 'the mirror placement is equally legal',
    );
    expect(engine.isSolved(crowns([1, 7, 8])), isFalse);
  });
}
