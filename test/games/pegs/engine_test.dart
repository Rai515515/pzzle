import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/pegs/engine.dart';

void main() {
  const engine = PegEngine();
  final start = engine.load({
    'board': ['oo.'],
    'goal': 2,
  });

  test('only a jump over a peg into an empty hole is legal', () {
    expect(engine.apply(start, (from: 1, to: 2)), isNull);
    expect(engine.apply(start, (from: 0, to: 1)), isNull);
  });

  test('the last peg must rest on the ring', () {
    expect(engine.isSolved(engine.apply(start, (from: 0, to: 2))!), isTrue);
    final other = engine.load({
      'board': ['oo.'],
      'goal': 0,
    });
    final done = engine.apply(other, (from: 0, to: 2))!;
    expect(engine.isSolved(done), isFalse);
    expect(engine.isLost(done), isTrue);
  });
}
