import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/migration/migration_engine.dart';

void main() {
  test('follower trails one leader step and matching formation can land', () {
    final engine = MigrationEngine({
      'id': 1,
      'w': 3,
      'h': 2,
      'grid': ['N..', '...'],
      'followers': 1,
      'delay': 1,
      'targets': [
        [0, 0],
        [1, 0],
      ],
    });
    var state = engine.initial();
    state = engine.input(state, 'right')!;
    expect(engine.birdPositions(state), [1, 0]);
    state = engine.input(state, 'land')!;
    expect(state.won, isTrue);
  });

  test('followers cannot share cells at landing', () {
    final engine = MigrationEngine({
      'id': 2,
      'w': 3,
      'h': 2,
      'grid': ['N..', '...'],
      'followers': 1,
      'delay': 1,
      'targets': [
        [0, 0],
        [1, 0],
      ],
    });
    final state = engine.input(engine.initial(), 'land')!;
    expect(state.lost, isTrue);
    expect(engine.input(state, 'right'), isNull);
  });

  test('wall movement is rejected', () {
    final engine = MigrationEngine({
      'id': 3,
      'w': 2,
      'h': 2,
      'grid': ['N#', '..'],
      'followers': 1,
      'delay': 1,
      'targets': [
        [0, 0],
        [0, 1],
      ],
    });
    expect(engine.input(engine.initial(), 'right'), isNull);
  });

  test('trail history stays bounded without changing delayed positions', () {
    final engine = MigrationEngine({
      'id': 4,
      'w': 3,
      'h': 3,
      'grid': ['N..', '...', '...'],
      'followers': 1,
      'delay': 1,
      'targets': [
        [0, 0],
        [0, 1],
      ],
    });
    var state = engine.initial();
    for (final direction in ['right', 'down', 'left', 'up']) {
      state = engine.input(state, direction)!;
    }
    expect(state.moves, 4);
    expect(state.path, hasLength(2));
    expect(engine.birdPositions(state), [0, 3]);
  });

  test('initial path history is immutable', () {
    final engine = MigrationEngine({
      'id': 5,
      'w': 3,
      'h': 2,
      'grid': ['N..', '...'],
      'followers': 1,
      'delay': 1,
      'targets': [
        [0, 0],
        [1, 0],
      ],
    });
    final path = engine.initial().path;
    expect(() => path.add(1), throwsUnsupportedError);
  });
}
