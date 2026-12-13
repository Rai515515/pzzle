import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/blockfit/engine.dart';

void main() {
  const engine = FitEngine();
  final start = engine.load({
    'board': ['##', '##'],
    'pieces': [
      [
        [0, 0],
        [1, 0],
      ],
      [
        [0, 0],
        [1, 0],
      ],
    ],
  });

  test('pieces may not stick out or overlap', () {
    expect(engine.apply(start, (piece: 0, origin: 1, turn: 0)), isNull);
    final one = engine.apply(start, (piece: 0, origin: 0, turn: 0))!;
    expect(engine.apply(one, (piece: 1, origin: 0, turn: 0)), isNull);
  });

  test('a full tray wins and a piece can be lifted again', () {
    final full = engine.apply(
      engine.apply(start, (piece: 1, origin: 0, turn: 0))!,
      (piece: 0, origin: 2, turn: 0),
    )!;
    expect(engine.isSolved(full), isTrue);
    expect(
      engine.isSolved(engine.apply(full, (piece: 0, origin: -1, turn: 0))!),
      isFalse,
    );
  });
}
