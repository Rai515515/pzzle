class InkblotState {
  const InkblotState({
    required this.levelId,
    required this.inked,
    required this.remaining,
    required this.moves,
    required this.won,
    required this.lost,
  });
  final int levelId;
  final Set<int> inked;
  final List<int> remaining;
  final int moves;
  final bool won, lost;
}

class InkblotEngine {
  InkblotEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      grid = (level['grid'] as List<dynamic>).cast<String>(),
      drops = (level['drops'] as List<dynamic>).cast<int>(),
      silhouette = {
        for (var y = 0; y < (level['h'] as int); y++)
          for (var x = 0; x < (level['w'] as int); x++)
            if ((level['grid'] as List<dynamic>)[y][x] == 's')
              y * (level['w'] as int) + x,
      };
  final int levelId, width, height;
  final List<String> grid;
  final List<int> drops;
  final Set<int> silhouette;

  InkblotState initial() => InkblotState(
    levelId: levelId,
    inked: const {},
    remaining: List.unmodifiable(drops),
    moves: 0,
    won: false,
    lost: false,
  );

  InkblotState? drop(InkblotState state, int cell, int dropIndex) {
    if (state.won ||
        state.lost ||
        dropIndex < 0 ||
        dropIndex >= state.remaining.length ||
        cell < 0 ||
        cell >= width * height ||
        state.inked.contains(cell) ||
        grid[cell ~/ width][cell % width] == '#')
      return null;
    final strength = state.remaining[dropIndex];
    final area = inkblotArea(grid, width, height, cell, strength, state.inked);
    final inked = Set<int>.of(state.inked)..addAll(area);
    final remaining = [...state.remaining]..removeAt(dropIndex);
    final won =
        remaining.isEmpty &&
        inked.length == silhouette.length &&
        inked.containsAll(silhouette);
    final lost = remaining.isEmpty && !won;
    return InkblotState(
      levelId: levelId,
      inked: Set.unmodifiable(inked),
      remaining: List.unmodifiable(remaining),
      moves: state.moves + 1,
      won: won,
      lost: lost,
    );
  }

  InkblotState? input(InkblotState state, String command) {
    final parts = command.split(':');
    if (parts.length != 3 || parts.first != 'drop') return null;
    return drop(
      state,
      int.tryParse(parts[1]) ?? -1,
      int.tryParse(parts[2]) ?? -1,
    );
  }
}

Set<int> inkblotArea(
  List<String> grid,
  int width,
  int height,
  int start,
  int strength,
  Set<int> blocked,
) {
  if (start < 0 ||
      start >= width * height ||
      blocked.contains(start) ||
      grid[start ~/ width][start % width] == '#')
    return const {};
  final distances = <int, int>{start: 0};
  final queue = <int>[start];
  for (var q = 0; q < queue.length; q++) {
    final current = queue[q];
    if (distances[current]! >= strength) continue;
    final x = current % width, y = current ~/ width;
    final neighbors = <int>[
      if (x > 0) current - 1,
      if (x + 1 < width) current + 1,
      if (y > 0) current - width,
      if (y + 1 < height) current + width,
    ];
    for (final next in neighbors) {
      if (blocked.contains(next) ||
          grid[next ~/ width][next % width] == '#' ||
          distances.containsKey(next))
        continue;
      distances[next] = distances[current]! + 1;
      queue.add(next);
    }
  }
  return distances.keys.toSet();
}
