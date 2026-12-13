import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/watersort/engine.dart';

void main() {
  const engine = WaterEngine();
  final start = engine.load({
    'size': 4,
    'caps': [4, 4, 2],
    'tubes': ['AABB', 'BBAA', ''],
  });

  test('illegal pours are refused', () {
    expect(
      engine.apply(start, (from: 2, to: 0)),
      isNull,
      reason: 'empty source',
    );
    expect(engine.apply(start, (from: 0, to: 0)), isNull);
    expect(
      engine.apply(start, (from: 0, to: 1)),
      isNull,
      reason: 'full target',
    );
    expect(
      engine.apply(start, (from: 0, to: 3)),
      isNull,
      reason: 'no such tube',
    );
  });

  test('a pour moves the whole top run but never overfills', () {
    final poured = engine.apply(start, (from: 0, to: 2))!;
    expect(poured.tubes, ['AA', 'BBAA', 'BB']);
    expect(
      engine.apply(poured, (from: 1, to: 2)),
      isNull,
      reason: 'short tube is full',
    );
    expect(engine.apply(poured, (from: 1, to: 0))!.tubes, ['AAAA', 'BB', 'BB']);
  });

  test('win needs each colour gathered in one tube', () {
    final split = engine.load({
      'size': 4,
      'caps': [4, 4, 4],
      'tubes': ['AA', 'AA', ''],
    });
    expect(engine.isSolved(split), isFalse);
    expect(
      engine.isSolved(
        engine.apply(
          engine.load({
            'size': 4,
            'caps': [4, 4],
            'tubes': ['AA', 'AA'],
          }),
          (from: 0, to: 1),
        )!,
      ),
      isTrue,
    );
  });
}
