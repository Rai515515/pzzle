import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/sokoban/engine.dart';

void main() {
  const engine = SokoEngine();
  final start = engine.load({
    'map': ['######', '#@\$ .#', '######'],
  });

  test('walls and blocked crates stop the keeper', () {
    expect(engine.apply(start, 0), isNull);
    expect(engine.apply(start, 3), isNull);
    expect(engine.apply(start, 7), isNull);
    final stacked = engine.load({
      'map': ['######', '#@\$\$.#', '######'],
    });
    expect(engine.apply(stacked, 1), isNull, reason: 'cannot push two crates');
  });

  test('pushing to the mark wins', () {
    final one = engine.apply(start, 1)!;
    expect(engine.isSolved(one), isFalse);
    final two = engine.apply(one, 1)!;
    expect(engine.isSolved(two), isTrue);
    expect(engine.apply(two, 1), isNull, reason: 'crate against the wall');
  });
}
