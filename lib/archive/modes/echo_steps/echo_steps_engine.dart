typedef EchoPath = List<String>;

class EchoState {
  const EchoState({
    required this.levelId,
    required this.player,
    required this.tick,
    required this.run,
    required this.currentPath,
    required this.ghostPaths,
    required this.won,
    required this.lost,
  });

  final int levelId;
  final int player;
  final int tick;
  final int run;
  final List<String> currentPath;
  final List<EchoPath> ghostPaths;
  final bool won;
  final bool lost;
}

class EchoStepsEngine {
  EchoStepsEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      grid = (level['grid'] as List<dynamic>).cast<String>(),
      runs = level['runs'] as int? ?? 2,
      budget = level['T'] as int? ?? 12 {
    start = _find('P');
    exit = _find('E');
    if (runs < 1 || budget < 1)
      throw const FormatException('Invalid Echo limits');
  }

  final int levelId;
  final int width;
  final int height;
  final List<String> grid;
  final int runs;
  final int budget;
  late final int start;
  late final int exit;

  int _find(String marker) {
    for (var y = 0; y < height; y++) {
      final x = grid[y].indexOf(marker);
      if (x >= 0) return y * width + x;
    }
    throw FormatException('Echo level is missing $marker');
  }

  EchoState initial() => EchoState(
    levelId: levelId,
    player: start,
    tick: 0,
    run: 1,
    currentPath: const [],
    ghostPaths: const [],
    won: false,
    lost: false,
  );

  int _step(int cell, String direction, Set<String> openDoors) {
    final delta = switch (direction) {
      'up' => -width,
      'down' => width,
      'left' => -1,
      'right' => 1,
      _ => 0,
    };
    if (delta == 0) return cell;
    final target = cell + delta;
    if ((direction == 'left' || direction == 'right') &&
        target ~/ width != cell ~/ width)
      return cell;
    if (target < 0 || target >= width * height) return cell;
    final tile = grid[target ~/ width][target % width];
    if (tile == '#' ||
        (tile.toUpperCase() == tile &&
            tile != 'P' &&
            tile != 'E' &&
            tile != '.' &&
            !openDoors.contains(tile)))
      return cell;
    return target;
  }

  Set<String> _openDoors(EchoState state, {int? player, List<int>? ghosts}) {
    final occupied = <int>{player ?? state.player, ...?ghosts};
    final open = <String>{};
    for (final cell in occupied) {
      if (cell < 0 || cell >= width * height) continue;
      final plate = grid[cell ~/ width][cell % width];
      if (plate == 'a' || plate == 'b' || plate == 'c') {
        open.add(plate.toUpperCase());
      }
    }
    return open;
  }

  List<int> ghostPositions(EchoState state, int tick) {
    final ghosts = List<int>.filled(state.ghostPaths.length, start);
    var player = start;
    for (var step = 0; step < tick; step++) {
      final open = _openDoors(state, player: player, ghosts: ghosts);
      if (step < state.currentPath.length) {
        player = _step(player, state.currentPath[step], open);
      }
      for (var ghost = 0; ghost < ghosts.length; ghost++) {
        final path = state.ghostPaths[ghost];
        if (step < path.length) {
          // A ghost replays its recorded move and stays if that cell is closed.
          ghosts[ghost] = _step(ghosts[ghost], path[step], open);
        }
      }
    }
    return List.unmodifiable(ghosts);
  }

  EchoState? input(EchoState state, String command) {
    if (state.won || state.lost) return null;
    if (command == 'end_run') return _endRun(state);
    if (!{'up', 'down', 'left', 'right'}.contains(command)) return null;
    final ghostsBefore = ghostPositions(state, state.tick);
    final open = _openDoors(state, ghosts: ghostsBefore);
    final player = _step(state.player, command, open);
    final tick = state.tick + 1;
    final path = [...state.currentPath, command];
    final won = player == exit;
    if (won) {
      return _copy(
        state,
        player: player,
        tick: tick,
        currentPath: path,
        won: true,
      );
    }
    final advanced = _copy(
      state,
      player: player,
      tick: tick,
      currentPath: path,
    );
    return tick >= budget ? _endRun(advanced) : advanced;
  }

  EchoState _endRun(EchoState state) {
    if (state.run >= runs) return _copy(state, lost: true);
    final ghosts = [
      ...state.ghostPaths,
      List<String>.unmodifiable(state.currentPath),
    ];
    return EchoState(
      levelId: state.levelId,
      player: start,
      tick: 0,
      run: state.run + 1,
      currentPath: const [],
      ghostPaths: List.unmodifiable(ghosts),
      won: false,
      lost: false,
    );
  }

  EchoState _copy(
    EchoState state, {
    int? player,
    int? tick,
    List<String>? currentPath,
    bool? won,
    bool? lost,
  }) => EchoState(
    levelId: state.levelId,
    player: player ?? state.player,
    tick: tick ?? state.tick,
    run: state.run,
    currentPath: List.unmodifiable(currentPath ?? state.currentPath),
    ghostPaths: state.ghostPaths,
    won: won ?? state.won,
    lost: lost ?? state.lost,
  );
}
