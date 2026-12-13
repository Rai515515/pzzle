import '../../lib/archive/modes/reverse_domino/reverse_domino_engine.dart';

int? solveReverseDomino(Map<String, dynamic> level) {
  final engine = ReverseDominoEngine(level);
  final cells = (level['pattern'] as List<dynamic>)
      .map((item) => (item['y'] as int) * engine.width + (item['x'] as int))
      .toList();
  final plain = level['plain'] as int;
  final split = level['split'] as int;
  final total = plain + split;
  if (cells.length != total || cells.toSet().length != total) return null;
  int? best;
  for (final source in cells) {
    for (final direction in dominoDirections) {
      for (final sourceIsSplit in [false, true]) {
        if ((sourceIsSplit && split == 0) || (!sourceIsSplit && plain == 0))
          continue;
        final remainingCells = cells.where((cell) => cell != source).toList();
        final plainNeeded = plain - (sourceIsSplit ? 0 : 1);
        if (plainNeeded < 0 || plainNeeded > remainingCells.length) continue;
        for (final plainCells in _subsets(remainingCells, plainNeeded)) {
          final splitCells = remainingCells
              .where((cell) => !plainCells.contains(cell))
              .toList();
          final sourceLast = sourceIsSplit || split == 0;
          final order = sourceIsSplit
              ? [...plainCells, ...splitCells, source]
              : [...plainCells, source, ...splitCells];
          var state = engine.initial();
          var valid = true;
          for (final cell in order) {
            final next = engine.input(state, 'place:$cell');
            if (next == null) {
              valid = false;
              break;
            }
            state = next;
          }
          if (!valid) continue;
          if (!sourceLast) {
            final selected = engine.input(state, 'select:$source');
            if (selected == null) continue;
            state = selected;
          }
          final result = engine.input(state, 'swipe_$direction');
          if (result?.won == true) {
            final par = total + 1 + (sourceLast ? 0 : 1);
            if (best == null || par < best) best = par;
          }
        }
      }
    }
  }
  return best;
}

Iterable<List<int>> _subsets(
  List<int> items,
  int count, [
  int start = 0,
  List<int>? picked,
]) sync* {
  final current = picked ?? <int>[];
  if (current.length == count) {
    yield List.of(current);
    return;
  }
  for (var i = start; i < items.length; i++) {
    current.add(items[i]);
    yield* _subsets(items, count, i + 1, current);
    current.removeLast();
  }
}
