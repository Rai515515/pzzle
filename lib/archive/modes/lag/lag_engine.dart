class LagState {
  const LagState({
    required this.player,
    required this.pending,
    required this.turn,
    required this.guardPhases,
    required this.won,
    required this.lost,
    required this.levelId,
  });
  final int player;
  final List<String> pending;
  final int turn;
  final List<int> guardPhases;
  final bool won;
  final bool lost;
  final int levelId;
}

class LagEngine {
  LagEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      grid = (level['grid'] as List<dynamic>).cast<String>(),
      guards = ((level['guards'] as List<dynamic>?) ?? [])
          .map((raw) => (raw as Map<String, dynamic>)['path'] as List<dynamic>)
          .map(
            (path) => path.map((rawCell) {
              final cell = rawCell as List<dynamic>;
              return (cell[1] as int) * (level['w'] as int) + (cell[0] as int);
            }).toList(),
          )
          .toList() {
    start = _find('P');
    exit = _find('E');
    spikes = {
      for (var y = 0; y < height; y++)
        for (var x = 0; x < width; x++)
          if (grid[y][x] == '^') y * width + x,
    };
  }

  final int width;
  final int levelId;
  final int height;
  final List<String> grid;
  final List<List<int>> guards;
  late final int start;
  late final int exit;
  late final Set<int> spikes;

  int _find(String marker) {
    for (var y = 0; y < height; y++) {
      final x = grid[y].indexOf(marker);
      if (x >= 0) return y * width + x;
    }
    throw FormatException('Lag level is missing $marker');
  }

  LagState initial() => LagState(
    player: start,
    pending: const ['', ''],
    turn: 0,
    guardPhases: List.filled(guards.length, 0),
    won: false,
    lost: false,
    levelId: levelId,
  );

  int _guardPosition(int guardIndex, int phase) {
    final path = guards[guardIndex];
    if (path.length == 1) return path.single;
    final span = path.length - 1;
    final index = phase <= span ? phase : 2 * span - phase;
    return path[index];
  }

  List<int> guardPositions(LagState state) => List.generate(
    guards.length,
    (index) => _guardPosition(index, state.guardPhases[index]),
  );

  LagState? input(LagState state, String command) {
    if (state.won ||
        state.lost ||
        !{'up', 'down', 'left', 'right', 'wait'}.contains(command))
      return null;
    final turn = state.turn + 1;
    var player = state.player;
    final execute = state.turn >= 2 ? state.pending.first : '';
    if (execute.isNotEmpty && execute != 'wait') {
      final delta = switch (execute) {
        'up' => -width,
        'down' => width,
        'left' => -1,
        'right' => 1,
        _ => 0,
      };
      final next = player + delta;
      final crosses =
          (execute == 'left' || execute == 'right') &&
          next ~/ width != player ~/ width;
      if (!crosses &&
          next >= 0 &&
          next < width * height &&
          grid[next ~/ width][next % width] != '#')
        player = next;
    }
    final phases = <int>[];
    final guardPositions = <int>[];
    for (var index = 0; index < guards.length; index++) {
      final path = guards[index];
      final cycle = path.length <= 1 ? 1 : 2 * (path.length - 1);
      final phase = (state.guardPhases[index] + 1) % cycle;
      phases.add(phase);
      guardPositions.add(_guardPosition(index, phase));
    }
    final spikesUp = turn.isEven && spikes.contains(player);
    final onGuard = guardPositions.contains(player);
    final swapped = guards.asMap().entries.any((entry) {
      final index = entry.key;
      final old = _guardPosition(index, state.guardPhases[index]);
      return old == state.player && guardPositions[index] == player;
    });
    final lost = spikesUp || onGuard || swapped;
    final pending = [state.pending.last, command];
    return LagState(
      player: player,
      pending: List.unmodifiable(pending),
      turn: turn,
      guardPhases: List.unmodifiable(phases),
      won: player == exit && !lost,
      lost: lost,
      levelId: levelId,
    );
  }
}
