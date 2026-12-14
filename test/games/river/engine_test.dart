import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/games/river/engine.dart';

void main() {
  const engine = RiverEngine();
  final farm = engine.load({
    'rule': 'guard',
    'kinds': 'FWGC',
    'names': ['Farmer', 'Wolf', 'Goat', 'Cabbage'],
    'boat': 2,
    'rowers': 'F',
    'apart': ['WG', 'GC'],
  });

  test('the goat is the only safe first passenger', () {
    expect(engine.legalMoves(farm), [5]);
  });

  test('a boat needs a rower and travellers from its own bank', () {
    expect(engine.apply(farm, 4), isNull);
    expect(engine.apply(engine.apply(farm, 5)!, 5 | 2), isNull);
    expect(engine.apply(farm, 7), isNull);
  });

  test('a wife may not ride with another husband', () {
    final s = engine.load({
      'rule': 'couples',
      'kinds': 'ABab',
      'names': ['Al', 'Bo', 'Ada', 'Bea'],
      'boat': 2,
      'rowers': 'ABab',
    });
    expect(engine.apply(s, 1 | 8), isNull);
    expect(engine.apply(s, 1 | 4), isNotNull);
  });
}
