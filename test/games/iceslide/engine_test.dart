import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/iceslide/engine.dart';

void main() {
  const engine = IceEngine();

  test('the puck slides to the edge and collects stars on the way', () {
    final s = engine.load({
      'rows': ['P.*X'],
    });
    final end = engine.apply(s, 1)!;
    expect(end.pucks, [3]);
    expect(end.gems, isEmpty);
    expect(engine.isSolved(end), isTrue);
    expect(engine.apply(s, 3), isNull);
    expect(engine.apply(s, 4), isNull);
  });

  test('sand and rocks stop a slide', () {
    final s = engine.load({
      'rows': ['P.s.X', '.....'],
    });
    expect(engine.apply(s, 1)!.pucks, [2]);
    final r = engine.load({
      'rows': ['P.#X'],
    });
    expect(engine.apply(r, 1)!.pucks, [1]);
  });
}
