import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/sudoku/engine.dart';

void main() {
  const engine = SudokuEngine();
  final start = engine.load({
    'size': 4,
    'boxW': 2,
    'boxH': 2,
    'diagonals': false,
    'givens': ['1234', '3412', '2143', '43..'],
  });

  test(
    'givens cannot be changed; out-of-range and no-op moves are rejected',
    () {
      expect(engine.apply(start, (cell: 0, digit: 2)), isNull);
      expect(engine.apply(start, (cell: 14, digit: 5)), isNull);
      expect(engine.apply(start, (cell: 16, digit: 1)), isNull);
      expect(engine.apply(start, (cell: 15, digit: 0)), isNull);
    },
  );

  test('a clashing digit is allowed, flagged and does not win', () {
    final wrong = engine.apply(engine.apply(start, (cell: 14, digit: 1))!, (
      cell: 15,
      digit: 1,
    ))!;
    expect(wrong.conflicts, containsAll([14, 15]));
    expect(engine.isSolved(wrong), isFalse);
  });

  test('filling every cell by the rules wins, and erasing undoes it', () {
    final won = engine.apply(engine.apply(start, (cell: 14, digit: 2))!, (
      cell: 15,
      digit: 1,
    ))!;
    expect(engine.isSolved(won), isTrue);
    expect(engine.isSolved(engine.apply(won, (cell: 15, digit: 0))!), isFalse);
  });

  test('diagonal rule applies when switched on', () {
    final crossed = engine.load({
      'size': 4,
      'boxW': 2,
      'boxH': 2,
      'diagonals': true,
      'givens': ['1234', '3412', '2143', '4321'],
    });
    expect(engine.isSolved(crossed), isFalse);
  });
}
