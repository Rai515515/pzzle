import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/slide/engine.dart';

void main() {
  const engine = SlideEngine();
  final start = engine.load({
    'w': 3,
    'h': 2,
    'tiles': [1, 2, 3, 4, 0, 5],
  });

  test('only tiles beside the gap move', () {
    expect(engine.apply(start, 0), isNull);
    expect(engine.apply(start, 4), isNull);
    expect(engine.apply(start, 6), isNull);
    expect(engine.legalMoves(start), [1, 3, 5]);
  });

  test('the last push wins, and a hint finds it off the stored path', () {
    expect(engine.isSolved(engine.apply(start, 5)!), isTrue);
    expect(engine.hint(start, const [], const [])!.move, 5);
  });
}
