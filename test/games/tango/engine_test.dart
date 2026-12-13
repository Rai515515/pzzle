import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/tango/engine.dart';

void main() {
  const engine = TangoEngine();
  final start = engine.load({
    'givens': ['S...', '....', '....', '....'],
    'signs': [
      [1, 2, '='],
    ],
  });
  TangoState fill(List<String> rows) => engine.load({
    'givens': rows,
    'signs': [
      [1, 2, '='],
    ],
  });

  test('givens and off-board cells are refused', () {
    expect(engine.apply(start, (cell: 0, value: 2)), isNull);
    expect(engine.apply(start, (cell: 16, value: 1)), isNull);
    expect(engine.apply(start, (cell: 1, value: 3)), isNull);
  });

  test('balance, runs and signs are all checked', () {
    expect(engine.isSolved(fill(['SMMS', 'MSSM', 'SMSM', 'MSMS'])), isTrue);
    expect(
      engine.isSolved(fill(['SSMM', 'MMSS', 'SMSM', 'MSMS'])),
      isFalse,
      reason: 'sign broken',
    );
    expect(
      fill(['SSS.', '....', '....', '....']).conflicts,
      containsAll([0, 1, 2]),
    );
  });
}
