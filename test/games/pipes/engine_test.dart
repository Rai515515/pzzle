import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/pipes/engine.dart';

void main() {
  const engine = PipeEngine();
  final start = engine.load({
    'w': 2,
    'h': 1,
    'source': 0,
    'tiles': [1, 8],
  });

  test('turning a tile rotates clockwise; bad indexes are refused', () {
    expect(engine.apply(start, 0)!.tiles, [2, 8]);
    expect(engine.apply(start, 2), isNull);
  });

  test('joined ends with every tile wet wins', () {
    expect(engine.isSolved(start), isFalse);
    expect(engine.isSolved(engine.apply(start, 0)!), isTrue);
  });
}
