class MigrationState {
  const MigrationState({
    required this.levelId,
    required this.path,
    required this.moveCount,
    required this.historyStart,
    required this.landed,
    required this.won,
    required this.lost,
  });
  final int levelId;
  final List<int> path;
  final int moveCount, historyStart;
  final bool landed, won, lost;
  int get leader => path.last;
  int get moves => moveCount;
}

class MigrationEngine {
  MigrationEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      grid = (level['grid'] as List<dynamic>).cast<String>(),
      followers = level['followers'] as int? ?? 1,
      delay = level['delay'] as int? ?? 1,
      targets = _readTargets(level) {
    final start = _findStart();
    _start = start;
    if (followers < 1 || delay < 1)
      throw const FormatException('Invalid flock size or delay');
    if (targets.length != followers + 1)
      throw const FormatException('Target count must match flock size');
  }
  final int levelId, width, height, followers, delay;
  final List<String> grid;
  final Set<int> targets;
  late final int _start;
  int get start => _start;

  static Set<int> _readTargets(Map<String, dynamic> level) {
    if (level['targets'] case final List<dynamic> list) {
      final width = level['w'] as int;
      return {
        for (final raw in list) (raw[1] as int) * width + (raw[0] as int),
      };
    }
    final grid = (level['grid'] as List<dynamic>).cast<String>();
    final width = level['w'] as int;
    return {
      for (var y = 0; y < grid.length; y++)
        for (var x = 0; x < width; x++)
          if (grid[y][x] == 't') y * width + x,
    };
  }

  int _findStart() {
    for (var y = 0; y < height; y++) {
      final x = grid[y].indexOf('N');
      if (x >= 0) return y * width + x;
    }
    throw const FormatException('Migration level is missing nest N');
  }

  MigrationState initial() => MigrationState(
    levelId: levelId,
    path: List.unmodifiable([_start]),
    moveCount: 0,
    historyStart: 0,
    landed: false,
    won: false,
    lost: false,
  );

  List<int> birdPositions(MigrationState state) {
    final count = followers + 1;
    return [
      state.leader,
      for (var i = 1; i < count; i++) _followerPosition(state, i),
    ];
  }

  int _followerPosition(MigrationState state, int follower) {
    final index = state.moves - follower * delay;
    if (index < 0) return _start;
    final localIndex = index - state.historyStart;
    return localIndex < 0 || localIndex >= state.path.length
        ? _start
        : state.path[localIndex];
  }

  MigrationState? input(MigrationState state, String command) {
    if (state.landed) return null;
    if (command == 'land') {
      final birds = birdPositions(state);
      final unique = birds.toSet();
      final won =
          unique.length == birds.length &&
          unique.length == targets.length &&
          unique.containsAll(targets);
      return MigrationState(
        levelId: levelId,
        path: state.path,
        moveCount: state.moves,
        historyStart: state.historyStart,
        landed: true,
        won: won,
        lost: !won,
      );
    }
    final delta = switch (command) {
      'up' => -width,
      'down' => width,
      'left' => -1,
      'right' => 1,
      _ => 0,
    };
    if (delta == 0) return null;
    final target = state.leader + delta;
    if ((command == 'left' || command == 'right') &&
        target ~/ width != state.leader ~/ width)
      return null;
    if (target < 0 ||
        target >= width * height ||
        grid[target ~/ width][target % width] == '#')
      return null;
    final moveCount = state.moves + 1;
    final trailLength = followers * delay + 1;
    final fullPath = [...state.path, target];
    final removeCount = fullPath.length > trailLength
        ? fullPath.length - trailLength
        : 0;
    final path = fullPath.skip(removeCount).toList(growable: false);
    return MigrationState(
      levelId: levelId,
      path: List.unmodifiable(path),
      moveCount: moveCount,
      historyStart: moveCount - path.length + 1,
      landed: false,
      won: false,
      lost: false,
    );
  }
}
