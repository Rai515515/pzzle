const railDirections = ['N', 'E', 'S', 'W'];

String oppositeRail(String direction) =>
    railDirections[(railDirections.indexOf(direction) + 2) % 4];

class RailTile {
  RailTile({
    required this.id,
    required this.x,
    required this.y,
    required Set<String> ports,
    required this.kind,
    required this.rotatable,
    required this.stationFor,
    required List<Map<String, String>> plans,
    required this.initialSetting,
  }) : ports = Set.unmodifiable(ports),
       plans = List.unmodifiable(plans.map(Map<String, String>.unmodifiable));

  final String id;
  final int x, y;
  final Set<String> ports;
  final String kind;
  final bool rotatable;
  final String? stationFor;
  final List<Map<String, String>> plans;
  final int initialSetting;

  Set<String> portsAt(int turns) => {
    for (final port in ports)
      railDirections[(railDirections.indexOf(port) + turns) % 4],
  };
}

class RailTrainSpec {
  const RailTrainSpec({
    required this.id,
    required this.start,
    required this.heading,
    required this.destination,
  });
  final String id, start, heading, destination;
}

class SwitchyardLayout {
  SwitchyardLayout({
    required this.width,
    required this.height,
    required Map<String, RailTile> tiles,
    required List<RailTrainSpec> trains,
  }) : tiles = Map.unmodifiable(tiles),
       trains = List.unmodifiable(trains),
       tileAt = Map.unmodifiable({
         for (final tile in tiles.values) tile.y * width + tile.x: tile.id,
       });

  final int width, height;
  final Map<String, RailTile> tiles;
  final List<RailTrainSpec> trains;
  final Map<int, String> tileAt;

  factory SwitchyardLayout.fromJson(Map<String, dynamic> json) {
    final width = json['width'];
    final height = json['height'];
    final rawTiles = json['tiles'];
    final rawTrains = json['trains'];
    if (width is! int ||
        height is! int ||
        width < 2 ||
        height < 2 ||
        rawTiles is! List<dynamic> ||
        rawTrains is! List<dynamic>) {
      throw const FormatException(
        'Switchyard board dimensions or lists are invalid.',
      );
    }
    final tiles = <String, RailTile>{};
    final coordinates = <int>{};
    for (final raw in rawTiles) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Switchyard track must be an object.');
      }
      final id = raw['id'];
      final x = raw['x'];
      final y = raw['y'];
      final ports = raw['ports'];
      final kind = raw['kind'];
      if (id is! String ||
          id.isEmpty ||
          tiles.containsKey(id) ||
          x is! int ||
          y is! int ||
          x < 0 ||
          y < 0 ||
          x >= width ||
          y >= height ||
          !coordinates.add(y * width + x) ||
          ports is! List<dynamic> ||
          ports.isEmpty ||
          ports.any((port) => !railDirections.contains(port)) ||
          ports.toSet().length != ports.length ||
          !{'track', 'crossing', 'junction', 'station'}.contains(kind)) {
        throw const FormatException('Switchyard track has invalid fields.');
      }
      final plansRaw = raw['plans'] ?? <dynamic>[];
      if (plansRaw is! List<dynamic>) {
        throw const FormatException('Junction plans must be a list.');
      }
      final plans = <Map<String, String>>[];
      for (final planRaw in plansRaw) {
        if (planRaw is! Map<String, dynamic> ||
            planRaw.entries.any(
              (entry) =>
                  !railDirections.contains(entry.key) ||
                  !railDirections.contains(entry.value),
            )) {
          throw const FormatException(
            'Junction plan contains an invalid route.',
          );
        }
        plans.add(planRaw.cast<String, String>());
      }
      final setting = raw['setting'] ?? 0;
      final stationFor = raw['stationFor'];
      if (setting is! int ||
          setting < 0 ||
          (kind == 'junction' &&
              (plans.length < 2 || setting >= plans.length)) ||
          (kind != 'junction' && plans.isNotEmpty) ||
          (kind == 'station' && stationFor is! String) ||
          (kind != 'station' && stationFor != null)) {
        throw const FormatException(
          'Switchyard station or junction data is invalid.',
        );
      }
      tiles[id] = RailTile(
        id: id,
        x: x,
        y: y,
        ports: ports.cast<String>().toSet(),
        kind: kind as String,
        rotatable: raw['rotatable'] == true,
        stationFor: stationFor as String?,
        plans: plans,
        initialSetting: setting,
      );
    }
    final trains = <RailTrainSpec>[];
    final trainIds = <String>{};
    for (final raw in rawTrains) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Switchyard train must be an object.');
      }
      final id = raw['id'];
      final start = raw['start'];
      final heading = raw['heading'];
      final destination = raw['destination'];
      if (id is! String ||
          !trainIds.add(id) ||
          start is! String ||
          heading is! String ||
          !railDirections.contains(heading) ||
          destination is! String ||
          tiles[start]?.kind == 'station' ||
          tiles[destination]?.stationFor != id) {
        throw const FormatException('Switchyard train definition is invalid.');
      }
      trains.add(
        RailTrainSpec(
          id: id,
          start: start,
          heading: heading,
          destination: destination,
        ),
      );
    }
    if (trains.isEmpty) throw const FormatException('A train is required.');
    return SwitchyardLayout(
      width: width,
      height: height,
      tiles: tiles,
      trains: trains,
    );
  }
}

class RailTrainState {
  const RailTrainState({
    required this.position,
    required this.heading,
    required this.entered,
    required this.held,
    required this.arrived,
  });
  final String position, heading;
  final bool entered, held, arrived;
}

class SwitchyardState {
  SwitchyardState({
    required this.layout,
    required Map<String, int> rotations,
    required Map<String, int> settings,
    required Map<String, RailTrainState> trains,
    required this.actions,
    required this.ticks,
    required this.won,
    required this.lost,
    this.failure,
  }) : rotations = Map.unmodifiable(rotations),
       settings = Map.unmodifiable(settings),
       trains = Map.unmodifiable(trains);

  final SwitchyardLayout layout;
  final Map<String, int> rotations, settings;
  final Map<String, RailTrainState> trains;
  final int actions, ticks;
  final bool won, lost;
  final String? failure;
}

class SwitchyardEngine {
  SwitchyardEngine(Map<String, dynamic> configuration)
    : layout = SwitchyardLayout.fromJson(configuration);
  final SwitchyardLayout layout;

  SwitchyardState initial() => SwitchyardState(
    layout: layout,
    rotations: {for (final id in layout.tiles.keys) id: 0},
    settings: {
      for (final tile in layout.tiles.values)
        if (tile.kind == 'junction') tile.id: tile.initialSetting,
    },
    trains: {
      for (final train in layout.trains)
        train.id: RailTrainState(
          position: train.start,
          heading: train.heading,
          entered: false,
          held: false,
          arrived: false,
        ),
    },
    actions: 0,
    ticks: 0,
    won: false,
    lost: false,
  );

  SwitchyardState? input(SwitchyardState state, Object command) {
    if (state.won || state.lost || command is! String) return null;
    final parts = command.split(':');
    if (parts.length == 2 && parts[0] == 'rotate') {
      final tile = layout.tiles[parts[1]];
      if (tile == null || !tile.rotatable) return null;
      return _copy(
        state,
        rotations: {
          ...state.rotations,
          tile.id: (state.rotations[tile.id]! + 1) % 4,
        },
        actions: state.actions + 1,
      );
    }
    if (parts.length == 2 && parts[0] == 'switch') {
      final tile = layout.tiles[parts[1]];
      if (tile == null || tile.kind != 'junction') return null;
      return _copy(
        state,
        settings: {
          ...state.settings,
          tile.id: (state.settings[tile.id]! + 1) % tile.plans.length,
        },
        actions: state.actions + 1,
      );
    }
    if (parts.length == 2 && (parts[0] == 'hold' || parts[0] == 'release')) {
      final train = state.trains[parts[1]];
      if (train == null ||
          train.arrived ||
          (parts[0] == 'hold' && train.held) ||
          (parts[0] == 'release' && !train.held))
        return null;
      final trains = {
        ...state.trains,
        parts[1]: RailTrainState(
          position: train.position,
          heading: train.heading,
          entered: train.entered,
          held: parts[0] == 'hold',
          arrived: train.arrived,
        ),
      };
      return _copy(state, trains: trains, actions: state.actions + 1);
    }
    if (command == 'dispatch') return _dispatch(state);
    return null;
  }

  SwitchyardState _dispatch(SwitchyardState state) {
    final moved = <String, RailTrainState>{};
    final edges = <String, (String, String)>{};
    String? failure;
    for (final spec in [
      ...layout.trains,
    ]..sort((a, b) => a.id.compareTo(b.id))) {
      final train = state.trains[spec.id]!;
      if (train.arrived || train.held) {
        moved[spec.id] = train;
        continue;
      }
      final current = layout.tiles[train.position]!;
      final direction = _nextDirection(state, current, train);
      if (direction == null) {
        failure = 'No connected route leaves ${current.id}.';
        break;
      }
      final next = _neighbor(current, direction);
      if (next == null ||
          !next
              .portsAt(state.rotations[next.id]!)
              .contains(oppositeRail(direction))) {
        failure = 'The rail is disconnected beyond ${current.id}.';
        break;
      }
      if (next.kind == 'station' && next.stationFor != spec.id) {
        failure = '${spec.id} entered the wrong platform.';
        break;
      }
      edges[spec.id] = (train.position, next.id);
      moved[spec.id] = RailTrainState(
        position: next.id,
        heading: direction,
        entered: true,
        held: false,
        arrived: next.id == spec.destination,
      );
    }
    if (failure == null) {
      for (var i = 0; i < layout.trains.length; i++) {
        final left = layout.trains[i].id;
        for (var j = i + 1; j < layout.trains.length; j++) {
          final right = layout.trains[j].id;
          if (moved[left]!.position == moved[right]!.position) {
            failure = 'Two trains reached the same track cell.';
          } else {
            final a = edges[left], b = edges[right];
            if (a != null && b != null && a.$1 == b.$2 && a.$2 == b.$1) {
              failure = 'The trains collided head-on between two cells.';
            }
          }
        }
      }
    }
    return _copy(
      state,
      trains: failure == null ? moved : state.trains,
      actions: state.actions + 1,
      ticks: state.ticks + 1,
      won: failure == null && moved.values.every((train) => train.arrived),
      lost: failure != null,
      failure: failure,
    );
  }

  String? _nextDirection(
    SwitchyardState state,
    RailTile tile,
    RailTrainState train,
  ) {
    final ports = tile.portsAt(state.rotations[tile.id]!);
    if (!train.entered)
      return ports.contains(train.heading) ? train.heading : null;
    final incoming = oppositeRail(train.heading);
    if (!ports.contains(incoming)) return null;
    if (tile.kind == 'crossing') {
      final straight = oppositeRail(incoming);
      return _connected(tile, straight, state) ? straight : null;
    }
    if (tile.kind == 'junction') {
      final selected = tile.plans[state.settings[tile.id]!][incoming];
      return selected != null && _connected(tile, selected, state)
          ? selected
          : null;
    }
    final exits = ports.where(
      (direction) =>
          direction != incoming && _connected(tile, direction, state),
    );
    return exits.length == 1 ? exits.first : null;
  }

  bool _connected(RailTile tile, String direction, SwitchyardState state) {
    if (!tile.portsAt(state.rotations[tile.id]!).contains(direction))
      return false;
    final neighbor = _neighbor(tile, direction);
    return neighbor != null &&
        neighbor
            .portsAt(state.rotations[neighbor.id]!)
            .contains(oppositeRail(direction));
  }

  RailTile? _neighbor(RailTile tile, String direction) {
    final offset = switch (direction) {
      'N' => -layout.width,
      'E' => 1,
      'S' => layout.width,
      _ => -1,
    };
    if ((direction == 'E' && tile.x == layout.width - 1) ||
        (direction == 'W' && tile.x == 0))
      return null;
    final at = (tile.y * layout.width + tile.x) + offset;
    final id = layout.tileAt[at];
    return id == null ? null : layout.tiles[id];
  }

  SwitchyardState _copy(
    SwitchyardState state, {
    Map<String, int>? rotations,
    Map<String, int>? settings,
    Map<String, RailTrainState>? trains,
    int? actions,
    int? ticks,
    bool? won,
    bool? lost,
    String? failure,
  }) => SwitchyardState(
    layout: state.layout,
    rotations: rotations ?? state.rotations,
    settings: settings ?? state.settings,
    trains: trains ?? state.trains,
    actions: actions ?? state.actions,
    ticks: ticks ?? state.ticks,
    won: won ?? state.won,
    lost: lost ?? state.lost,
    failure: failure,
  );
}
