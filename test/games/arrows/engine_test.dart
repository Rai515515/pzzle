import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/arrows/engine.dart';

void main() {
  const engine = ArrowEngine();
  final start = engine.load({
    'w': 3,
    'h': 1,
    'pieces': [
      {
        'cells': [0],
        'dir': 1,
      },
      {
        'cells': [2],
        'dir': 1,
      },
    ],
  });

  test('a blocked tap costs a heart and three lose', () {
    var s = engine.apply(start, 0)!;
    expect(s.hearts, 2);
    expect(s.gone, isEmpty);
    s = engine.apply(engine.apply(s, 0)!, 0)!;
    expect(engine.isLost(s), isTrue);
    expect(engine.apply(s, 1), isNull);
  });

  test('clearing in the right order wins', () {
    final s = engine.apply(engine.apply(start, 1)!, 0)!;
    expect(engine.isSolved(s), isTrue);
    expect(engine.apply(s, 0), isNull);
    expect(engine.apply(start, 5), isNull);
  });
}
