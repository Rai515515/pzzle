import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/untangle/engine.dart';

void main() {
  const engine = KnotEngine();
  Map<String, dynamic> data(List<int> pinned) => {
    'holes': [
      [0, 0],
      [2, 0],
      [0, 2],
      [2, 2],
      [1, 3],
    ],
    'at': [0, 3, 1, 2],
    'edges': [
      [0, 1],
      [2, 3],
    ],
    'pinned': pinned,
  };

  test('occupied holes and pinned dots are refused', () {
    final s = engine.load(data([1]));
    expect(engine.apply(s, (dot: 0, hole: 1)), isNull);
    expect(engine.apply(s, (dot: 1, hole: 4)), isNull);
  });

  test('a crossing is tangled until a dot moves away', () {
    final s = engine.load(data([]));
    expect(s.tangled, {0, 1});
    expect(engine.isSolved(engine.apply(s, (dot: 0, hole: 4))!), isTrue);
  });
}
