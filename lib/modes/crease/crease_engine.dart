class CreaseState {
  const CreaseState({
    required this.levelId,
    required this.width,
    required this.height,
    required this.cells,
    required this.folds,
    required this.won,
    required this.lost,
  });
  final int levelId, width, height, folds;
  final List<List<String>> cells;
  final bool won, lost;
}

class CreaseEngine {
  CreaseEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      maxFolds = level['maxFolds'] as int? ?? ((level['par'] as int? ?? 1) + 2),
      initialGrid = (level['grid'] as List<dynamic>).cast<String>();

  final int levelId, width, height, maxFolds;
  final List<String> initialGrid;

  CreaseState initial() {
    final cells = <List<String>>[];
    for (final row in initialGrid) {
      for (final token in row.split('')) {
        cells.add(token == '.' ? const [] : [token]);
      }
    }
    return _state(width, height, cells, 0);
  }

  CreaseState? fold(CreaseState state, String axis, String side, int line) {
    if (state.won || state.lost) return null;
    final vertical = axis == 'v';
    final extent = vertical ? state.width : state.height;
    final lowSide = side == 'left' || side == 'up';
    if ((axis != 'v' && axis != 'h') ||
        (vertical && side != 'left' && side != 'right') ||
        (!vertical && side != 'up' && side != 'down') ||
        line < 1 ||
        line >= extent)
      return null;
    final moving = lowSide ? line : extent - line;
    final fixed = extent - moving;
    if (moving > fixed) return null;
    final nextWidth = vertical ? fixed : state.width;
    final nextHeight = vertical ? state.height : fixed;
    final next = List.generate(nextWidth * nextHeight, (_) => <String>[]);
    for (var y = 0; y < state.height; y++) {
      for (var x = 0; x < state.width; x++) {
        final source = y * state.width + x;
        final isMoving = lowSide
            ? (vertical ? x < line : y < line)
            : (vertical ? x >= line : y >= line);
        final nx = vertical
            ? (isMoving
                  ? (lowSide ? line - 1 - x : 2 * line - 1 - x)
                  : (lowSide ? x - line : x))
            : x;
        final ny = vertical
            ? y
            : (isMoving
                  ? (lowSide ? line - 1 - y : 2 * line - 1 - y)
                  : (lowSide ? y - line : y));
        if (nx < 0 || ny < 0 || nx >= nextWidth || ny >= nextHeight) continue;
        final target = ny * nextWidth + nx;
        final tokens = isMoving
            ? state.cells[source].reversed
            : state.cells[source];
        next[target].addAll(tokens);
      }
    }
    return _state(nextWidth, nextHeight, next, state.folds + 1);
  }

  bool _isWon(List<List<String>> cells) {
    final targets = cells
        .expand((stack) => stack)
        .where((c) => c == c.toUpperCase() && c != '.');
    return targets.isNotEmpty &&
        targets.every(
          (target) => cells.any(
            (stack) =>
                stack.contains(target) && stack.contains(target.toLowerCase()),
          ),
        );
  }

  CreaseState _state(int w, int h, List<List<String>> cells, int folds) {
    final frozen = List<List<String>>.unmodifiable(
      cells.map(List<String>.unmodifiable),
    );
    final won = _isWon(frozen);
    return CreaseState(
      levelId: levelId,
      width: w,
      height: h,
      cells: frozen,
      folds: folds,
      won: won,
      lost: !won && folds >= maxFolds,
    );
  }
}
