import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/laser/engine.dart';

void main() {
  const engine = LaserEngine();
  final start = engine.load({
    'w': 3,
    'h': 2,
    'source': [0, 1],
    'walls': [0],
    'targets': [4],
    'mirrors': 1,
  });

  test('walls, stars and pieces beyond stock are refused', () {
    expect(engine.apply(start, (cell: 0, kind: 1)), isNull);
    expect(engine.apply(start, (cell: 4, kind: 1)), isNull);
    final one = engine.apply(start, (cell: 1, kind: 2))!;
    expect(engine.apply(one, (cell: 2, kind: 1)), isNull);
  });

  test('a mirror turns the beam onto the star', () {
    expect(engine.isSolved(start), isFalse);
    expect(engine.isSolved(engine.apply(start, (cell: 1, kind: 2))!), isTrue);
  });
}
