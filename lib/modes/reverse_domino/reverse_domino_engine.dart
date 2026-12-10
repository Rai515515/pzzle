const dominoDirections = ['up', 'left', 'right', 'down'];

class DominoState {
  const DominoState({
    required this.levelId,
    required this.standing,
    required this.fallen,
    required this.selected,
    required this.plainLeft,
    required this.splitLeft,
    required this.moves,
    required this.won,
    required this.didPush,
  });
  final int levelId;
  final Map<int, String> standing;
  final Map<int, String> fallen;
  final int? selected;
  final int plainLeft;
  final int splitLeft;
  final int moves;
  final bool won;
  final bool didPush;
}

class _Push {
  const _Push(this.source, this.cell, this.direction);
  final int source;
  final int cell;
  final String direction;
}

Map<int, String> _parsePattern(Map<String, dynamic> level) {
  final result = <int, String>{};
  for (final raw in level['pattern'] as List<dynamic>) {
    final item = raw as Map<String, dynamic>;
    final cell = (item['y'] as int) * (level['w'] as int) + (item['x'] as int);
    result[cell] = item['dir'] as String;
  }
  return Map.unmodifiable(result);
}

class ReverseDominoEngine {
  ReverseDominoEngine(Map<String, dynamic> level)
    : levelId = level['id'] as int,
      width = level['w'] as int,
      height = level['h'] as int,
      grid = (level['grid'] as List<dynamic>).cast<String>(),
      plain = level['plain'] as int,
      split = level['split'] as int,
      pattern = _parsePattern(level);

  final int levelId;
  final int width;
  final int height;
  final List<String> grid;
  final int plain;
  final int split;
  final Map<int, String> pattern;

  DominoState initial() => DominoState(
    levelId: levelId,
    standing: const {},
    fallen: const {},
    selected: null,
    plainLeft: plain,
    splitLeft: split,
    moves: 0,
    won: false,
    didPush: false,
  );

  bool isFloor(int cell) =>
      cell >= 0 &&
      cell < width * height &&
      grid[cell ~/ width][cell % width] != '#';

  DominoState? input(DominoState state, String action) {
    if (state.won || state.didPush) return null;
    if (action.startsWith('place:')) {
      final cell = int.tryParse(action.substring(6));
      if (cell == null || !isFloor(cell) || state.fallen.containsKey(cell))
        return null;
      final standing = Map<int, String>.of(state.standing);
      var plainLeft = state.plainLeft;
      var splitLeft = state.splitLeft;
      if (standing.containsKey(cell)) {
        final removed = standing.remove(cell)!;
        if (removed == 'plain')
          plainLeft++;
        else
          splitLeft++;
      } else if (plainLeft > 0) {
        standing[cell] = 'plain';
        plainLeft--;
      } else if (splitLeft > 0) {
        standing[cell] = 'split';
        splitLeft--;
      } else {
        return null;
      }
      return _state(
        state,
        standing: standing,
        plainLeft: plainLeft,
        splitLeft: splitLeft,
        selected: cell,
        clearSelection: !standing.containsKey(cell),
      );
    }
    if (action.startsWith('select:')) {
      final cell = int.tryParse(action.substring(7));
      if (cell == null || !state.standing.containsKey(cell)) return null;
      return _state(state, selected: cell);
    }
    if (action.startsWith('swipe_') &&
        state.selected != null &&
        !state.didPush) {
      final direction = action.substring(6);
      if (!dominoDirections.contains(direction)) return null;
      return _push(state, state.selected!, direction);
    }
    return null;
  }

  DominoState _state(
    DominoState old, {
    Map<int, String>? standing,
    Map<int, String>? fallen,
    int? selected,
    bool clearSelection = false,
    int? plainLeft,
    int? splitLeft,
    int? moves,
    bool? won,
  }) => DominoState(
    levelId: old.levelId,
    standing: Map.unmodifiable(standing ?? old.standing),
    fallen: Map.unmodifiable(fallen ?? old.fallen),
    selected: clearSelection ? null : selected ?? old.selected,
    plainLeft: plainLeft ?? old.plainLeft,
    splitLeft: splitLeft ?? old.splitLeft,
    moves: moves ?? old.moves,
    won: won ?? old.won,
    didPush: old.didPush,
  );

  int? _delta(String direction) => switch (direction) {
    'up' => -width,
    'down' => width,
    'left' => -1,
    'right' => 1,
    _ => null,
  };

  List<String> _perpendicular(String direction) =>
      direction == 'up' || direction == 'down'
      ? ['left', 'right']
      : ['up', 'down'];

  DominoState _push(DominoState state, int cell, String direction) {
    final standing = Map<int, String>.of(state.standing);
    final fallen = Map<int, String>.of(state.fallen);
    final firstDelta = _delta(direction)!;
    final firstTarget = cell + firstDelta;
    final crosses =
        (direction == 'left' || direction == 'right') &&
        firstTarget ~/ width != cell ~/ width;
    if (!isFloor(firstTarget) || crosses)
      return _afterPush(state, moves: state.moves + 1);
    var wave = <_Push>[_Push(cell, cell, direction)];
    while (wave.isNotEmpty) {
      wave.sort((a, b) => a.source.compareTo(b.source));
      final nextWave = <_Push>[];
      final processed = <int>{};
      for (final push in wave) {
        final type = standing[push.cell];
        if (type == null ||
            fallen.containsKey(push.cell) ||
            !processed.add(push.cell))
          continue;
        standing.remove(push.cell);
        fallen[push.cell] = push.direction;
        final directions = type == 'plain'
            ? [push.direction]
            : [push.direction, ..._perpendicular(push.direction)];
        for (final directionToPush in directions) {
          final target = push.cell + _delta(directionToPush)!;
          final isRowWrap =
              (directionToPush == 'left' || directionToPush == 'right') &&
              target ~/ width != push.cell ~/ width;
          if (isFloor(target) && !isRowWrap)
            nextWave.add(_Push(push.cell, target, directionToPush));
        }
      }
      wave = nextWave;
    }
    final won =
        state.plainLeft == 0 &&
        state.splitLeft == 0 &&
        standing.isEmpty &&
        _samePattern(fallen);
    return _afterPush(
      state,
      standing: standing,
      fallen: fallen,
      moves: state.moves + 1,
      won: won,
    );
  }

  DominoState _afterPush(
    DominoState state, {
    Map<int, String>? standing,
    Map<int, String>? fallen,
    required int moves,
    bool won = false,
  }) => DominoState(
    levelId: state.levelId,
    standing: Map.unmodifiable(standing ?? state.standing),
    fallen: Map.unmodifiable(fallen ?? state.fallen),
    selected: null,
    plainLeft: state.plainLeft,
    splitLeft: state.splitLeft,
    moves: moves,
    won: won,
    didPush: true,
  );

  bool _samePattern(Map<int, String> fallen) {
    if (fallen.length != pattern.length) return false;
    return pattern.entries.every((entry) => fallen[entry.key] == entry.value);
  }
}
