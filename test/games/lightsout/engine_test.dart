import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/lightsout/engine.dart';

void main() {
  const engine = LampEngine();
  final start = engine.load({
    'shape': 'plus',
    'grid': ['110', '10a', '000'],
  });

  test('stones and off-board presses are refused', () {
    expect(engine.apply(start, 5), isNull);
    expect(engine.apply(start, 9), isNull);
    expect(engine.apply(start, -1), isNull);
  });

  test('a press flips a cross, twice undoes it, and darkness wins', () {
    final won = engine.apply(start, 0)!;
    expect(engine.isSolved(won), isTrue);
    expect(engine.apply(won, 0)!.lit, start.lit);
  });

  test('wrap joins the edges', () {
    final s = engine.load({
      'shape': 'plus',
      'wrap': true,
      'grid': ['000', '000', '000'],
    });
    expect(s.area(0), containsAll([0, 1, 2, 3, 6]));
  });
}
