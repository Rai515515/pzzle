import '../lib/modes/reverse_domino/reverse_domino_engine.dart';

int? solveReverseDomino(Map<String, dynamic> level) {
  final engine = ReverseDominoEngine(level);
  final initial = engine.initial();
  for (var cell = 0; cell < engine.width * engine.height; cell++) {
    if (!engine.isFloor(cell)) continue;
    final placed = engine.input(initial, 'place:$cell');
    if (placed == null) continue;
    for (final direction in dominoDirections) {
      final result = engine.input(placed, 'swipe_$direction');
      if (result?.won == true) return 2;
    }
  }
  return null;
}
