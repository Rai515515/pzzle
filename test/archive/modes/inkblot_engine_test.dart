import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/inkblot/inkblot_engine.dart';

void main() {
  test('a correct splash fills the silhouette and wins', () {
    final engine = InkblotEngine({
      'id': 1,
      'w': 3,
      'h': 1,
      'grid': ['ss.'],
      'drops': [1],
    });
    final state = engine.drop(engine.initial(), 0, 0)!;
    expect(state.inked, {0, 1});
    expect(state.won, isTrue);
    expect(state.lost, isFalse);
  });

  test('ink cannot pass through walls or existing ink', () {
    final grid = ['...'];
    expect(inkblotArea(grid, 3, 1, 0, 3, {1}), {0});
    expect(inkblotArea(['.#.'], 3, 1, 0, 4, {}), {0});
  });

  test('outside ink at the last drop is a loss', () {
    final engine = InkblotEngine({
      'id': 2,
      'w': 3,
      'h': 1,
      'grid': ['ss.'],
      'drops': [1],
    });
    final state = engine.drop(engine.initial(), 2, 0)!;
    expect(state.won, isFalse);
    expect(state.lost, isTrue);
  });
}
