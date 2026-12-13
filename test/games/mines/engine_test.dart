import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/mines/engine.dart';

void main() {
  const engine = MineEngine();
  final start = engine.load({
    'w': 3,
    'h': 3,
    'mines': [8],
    'open': [2],
  });

  test('opening a zero floods, shown cells cannot be moved on', () {
    expect(start.shown.length, 8);
    expect(engine.apply(start, (cell: 2, action: 0)), isNull);
    expect(engine.apply(start, (cell: 9, action: 0)), isNull);
  });

  test('all safe squares open wins; a mine loses; a flag blocks digging', () {
    expect(engine.isSolved(start), isTrue);
    final fresh = engine.load({
      'w': 3,
      'h': 1,
      'mines': [1],
      'open': <int>[],
    });
    expect(engine.isLost(engine.apply(fresh, (cell: 1, action: 0))!), isTrue);
    final flagged = engine.apply(fresh, (cell: 0, action: 1))!;
    expect(engine.apply(flagged, (cell: 0, action: 0)), isNull);
    expect(
      engine.isSolved(
        engine.apply(engine.apply(fresh, (cell: 0, action: 0))!, (
          cell: 2,
          action: 0,
        ))!,
      ),
      isTrue,
    );
  });
}
