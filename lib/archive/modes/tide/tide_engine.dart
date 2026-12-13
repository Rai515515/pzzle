class TideState {
  const TideState({
    required this.player,
    required this.crates,
    required this.water,
    required this.moves,
    required this.won,
    required this.lost,
    required this.levelId,
  });
  final int player;
  final Set<int> crates;
  final int water;
  final int moves;
  final bool won;
  final bool lost;
  final int levelId;
}

class TideEngine {
  TideEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      grid = (level['grid'] as List<dynamic>).cast<String>(),
      heights = (level['heights'] as List<dynamic>).cast<String>(),
      riseEvery = level['riseEvery'] as int? ?? 2 {
    final start = _find('P');
    _start = start;
  }

  final int width;
  final int levelId;
  final int height;
  final List<String> grid;
  final List<String> heights;
  final int riseEvery;
  late final int _start;

  int get start => _start;
  Set<int> get cratesAtStart => {
    for (var y = 0; y < height; y++)
      for (var x = 0; x < width; x++)
        if (grid[y][x] == 'C') y * width + x,
  };

  int _find(String marker) {
    for (var y = 0; y < height; y++) {
      final x = grid[y].indexOf(marker);
      if (x >= 0) return y * width + x;
    }
    throw FormatException('Level is missing $marker');
  }

  int get exit => _find('E');
  bool isFloor(int cell) =>
      cell >= 0 &&
      cell < width * height &&
      grid[cell ~/ width][cell % width] != '#';
  int _heightAt(int cell, Set<int> crates) =>
      int.parse(heights[cell ~/ width][cell % width]) +
      (crates.contains(cell) ? 1 : 0);

  TideState initial() => TideState(
    player: start,
    crates: Set.unmodifiable(cratesAtStart),
    water: 0,
    moves: 0,
    won: false,
    lost: false,
    levelId: levelId,
  );

  TideState? move(TideState state, String direction) {
    if (state.won || state.lost) return null;
    final delta = switch (direction) {
      'up' => -width,
      'down' => width,
      'left' => -1,
      'right' => 1,
      _ => 0,
    };
    if (delta == 0) return null;
    final target = state.player + delta;
    if (!isFloor(target) ||
        (direction == 'left' && target ~/ width != state.player ~/ width) ||
        (direction == 'right' && target ~/ width != state.player ~/ width))
      return null;
    final crates = Set<int>.of(state.crates);
    if (crates.contains(target)) {
      final beyond = target + delta;
      if (!isFloor(beyond) ||
          crates.contains(beyond) ||
          (direction == 'left' && beyond ~/ width != target ~/ width) ||
          (direction == 'right' && beyond ~/ width != target ~/ width))
        return null;
      crates.remove(target);
      crates.add(beyond);
    }
    if (_heightAt(target, crates) - _heightAt(state.player, state.crates) > 1)
      return null;
    final moves = state.moves + 1;
    final water = moves % riseEvery == 0 ? state.water + 1 : state.water;
    final won = target == exit;
    final lost = !won && _heightAt(target, crates) < water;
    return TideState(
      player: target,
      crates: Set.unmodifiable(crates),
      water: water,
      moves: moves,
      won: won,
      lost: lost,
      levelId: levelId,
    );
  }
}
