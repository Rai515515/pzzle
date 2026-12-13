import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/codebreaker/engine.dart';

void main() {
  const engine = CodeEngine();
  final start = engine.load({
    'length': 3,
    'colours': 4,
    'rows': 2,
    'secret': [1, 1, 2],
  });

  test('short and out-of-range guesses are refused', () {
    expect(engine.apply(start, [1, 1]), isNull);
    expect(engine.apply(start, [1, 1, 4]), isNull);
  });

  test('scoring counts places and colours without double counting', () {
    expect(start.score([1, 2, 1]), (1, 2));
    expect(start.score([3, 3, 3]), (0, 0));
  });

  test('the exact code wins; running out of rows loses', () {
    expect(engine.isSolved(engine.apply(start, [1, 1, 2])!), isTrue);
    final lost = engine.apply(engine.apply(start, [0, 0, 0])!, [0, 0, 0])!;
    expect(engine.isLost(lost), isTrue);
    expect(engine.apply(lost, [1, 1, 2]), isNull);
  });
}
