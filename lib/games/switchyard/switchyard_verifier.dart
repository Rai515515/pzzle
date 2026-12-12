import '../core/campaign_level.dart';
import '../core/campaign_verifier.dart';
import 'switchyard_engine.dart';

/// Replays witnesses with a deliberately separate, compact coordinate model.
/// It does not instantiate or call SwitchyardEngine transitions.
class SwitchyardVerifier implements IndependentCampaignVerifier {
  const SwitchyardVerifier();

  @override
  bool validate(CampaignLevel level) {
    final config = level.configuration;
    try {
      final width = config['width'] as int;
      final height = config['height'] as int;
      final tiles = (config['tiles'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final trains = (config['trains'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final ids = tiles.map((tile) => tile['id'] as String).toSet();
      final locations = tiles
          .map((tile) => '${tile['x']},${tile['y']}')
          .toSet();
      final stationIds = tiles
          .where((tile) => tile['kind'] == 'station')
          .map((tile) => tile['stationFor'])
          .toList();
      if (width < 2 ||
          height < 2 ||
          ids.length != tiles.length ||
          locations.length != tiles.length ||
          trains.isEmpty ||
          trains.map((train) => train['id']).toSet().length != trains.length ||
          stationIds.toSet().length != stationIds.length ||
          trains.any(
            (train) =>
                !ids.contains(train['start']) ||
                !ids.contains(train['destination']),
          ) ||
          level.par != level.solution.length ||
          level.mechanicTags.isEmpty) {
        return false;
      }
      for (final tile in tiles) {
        final ports = (tile['ports'] as List<dynamic>).cast<String>();
        if (ports.isEmpty ||
            ports.toSet().length != ports.length ||
            ports.any((port) => !railDirections.contains(port)))
          return false;
        if (tile['kind'] == 'junction') {
          final plans = tile['plans'] as List<dynamic>;
          if (plans.length < 2 || (tile['setting'] as int) >= plans.length)
            return false;
        }
      }
      return true;
    } on Object {
      return false;
    }
  }

  @override
  bool verifyWitness(CampaignLevel level, {List<dynamic>? actions}) {
    if (!validate(level)) return false;
    try {
      final cfg = level.configuration;
      final w = cfg['width'] as int;
      final tiles = <String, Map<String, dynamic>>{
        for (final item in (cfg['tiles'] as List<dynamic>))
          (item as Map<String, dynamic>)['id'] as String: item,
      };
      final byCell = <int, String>{
        for (final tile in tiles.values)
          (tile['y'] as int) * w + (tile['x'] as int): tile['id'] as String,
      };
      final trains = <String, Map<String, dynamic>>{};
      for (final spec
          in (cfg['trains'] as List<dynamic>).cast<Map<String, dynamic>>()) {
        trains[spec['id'] as String] = {
          'pos': spec['start'],
          'dir': spec['heading'],
          'entered': false,
          'held': false,
          'arrived': false,
          'goal': spec['destination'],
        };
      }
      final rotations = <String, int>{for (final id in tiles.keys) id: 0};
      final settings = <String, int>{
        for (final entry in tiles.entries)
          if (entry.value['kind'] == 'junction')
            entry.key: entry.value['setting'] as int? ?? 0,
      };
      for (final rawAction in actions ?? level.solution) {
        if (rawAction is! String) return false;
        final parts = rawAction.split(':');
        if (rawAction == 'dispatch') {
          final old = {
            for (final entry in trains.entries)
              entry.key: Map<String, dynamic>.of(entry.value),
          };
          final proposed = <String, Map<String, dynamic>>{};
          for (final name in (trains.keys.toList()..sort())) {
            final actor = old[name]!;
            if (actor['arrived'] == true || actor['held'] == true) {
              proposed[name] = actor;
              continue;
            }
            final tile = tiles[actor['pos']]!;
            final dir = _independentNext(
              tile: tile,
              actor: actor,
              allTiles: tiles,
              cellIndex: byCell,
              width: w,
              rotations: rotations,
              settings: settings,
            );
            if (dir == null) return false;
            final nextId = _independentNeighbor(tile, dir, byCell, w);
            if (nextId == null) return false;
            final nextTile = tiles[nextId]!;
            final nextPorts = _orientedPorts(nextTile, rotations[nextId] ?? 0);
            if (!nextPorts.contains(_opposite(dir))) return false;
            if (nextTile['kind'] == 'station' && nextTile['stationFor'] != name)
              return false;
            proposed[name] = {
              ...actor,
              'pos': nextId,
              'dir': dir,
              'entered': true,
              'arrived': nextId == actor['goal'],
            };
          }
          for (var i = 0; i < old.length; i++) {
            final left = old.keys.toList()..sort();
            for (var j = i + 1; j < left.length; j++) {
              final a = left[i], b = left[j];
              if (proposed[a]!['pos'] == proposed[b]!['pos']) return false;
              final changedA = old[a]!['pos'] != proposed[a]!['pos'];
              final changedB = old[b]!['pos'] != proposed[b]!['pos'];
              if (changedA &&
                  changedB &&
                  old[a]!['pos'] == proposed[b]!['pos'] &&
                  old[b]!['pos'] == proposed[a]!['pos'])
                return false;
            }
          }
          trains
            ..clear()
            ..addAll(proposed);
          continue;
        }
        if (parts.length != 2) return false;
        final id = parts[1];
        if (parts[0] == 'rotate') {
          if (tiles[id]?['rotatable'] != true) return false;
          rotations[id] = ((rotations[id] ?? 0) + 1) % 4;
        } else if (parts[0] == 'switch') {
          final plans = tiles[id]?['plans'];
          if (plans is! List<dynamic> || plans.length < 2) return false;
          settings[id] = ((settings[id] ?? 0) + 1) % plans.length;
        } else if (parts[0] == 'hold' || parts[0] == 'release') {
          final actor = trains[id];
          if (actor == null ||
              actor['arrived'] == true ||
              (parts[0] == 'hold' && actor['held'] == true) ||
              (parts[0] == 'release' && actor['held'] != true))
            return false;
          actor['held'] = parts[0] == 'hold';
        } else {
          return false;
        }
      }
      return trains.values.every((actor) => actor['arrived'] == true);
    } on Object {
      return false;
    }
  }
}

String? _independentNext({
  required Map<String, dynamic> tile,
  required Map<String, dynamic> actor,
  required Map<String, Map<String, dynamic>> allTiles,
  required Map<int, String> cellIndex,
  required int width,
  required Map<String, int> rotations,
  required Map<String, int> settings,
}) {
  final id = tile['id'] as String;
  final direction = actor['dir'] as String;
  final ports = _orientedPorts(tile, rotations[id] ?? 0);
  if (actor['entered'] != true)
    return ports.contains(direction) ? direction : null;
  final entry = _opposite(direction);
  if (!ports.contains(entry)) return null;
  if (tile['kind'] == 'crossing') {
    final out = _opposite(entry);
    return _hasNeighbor(tile, out, allTiles, cellIndex, width, rotations)
        ? out
        : null;
  }
  if (tile['kind'] == 'junction') {
    final plans =
        (tile['plans'] as List<dynamic>)[settings[id] ?? 0]
            as Map<String, dynamic>;
    final out = plans[entry] as String?;
    return out != null &&
            _hasNeighbor(tile, out, allTiles, cellIndex, width, rotations)
        ? out
        : null;
  }
  final exits = ports
      .where(
        (port) =>
            port != entry &&
            _hasNeighbor(tile, port, allTiles, cellIndex, width, rotations),
      )
      .toList();
  return exits.length == 1 ? exits.single : null;
}

Set<String> _orientedPorts(Map<String, dynamic> tile, int turns) => {
  for (final port in (tile['ports'] as List<dynamic>).cast<String>())
    railDirections[(railDirections.indexOf(port) + turns) % 4],
};

bool _hasNeighbor(
  Map<String, dynamic> tile,
  String direction,
  Map<String, Map<String, dynamic>> allTiles,
  Map<int, String> cells,
  int width,
  Map<String, int> rotations,
) {
  final next = _independentNeighbor(tile, direction, cells, width);
  if (next == null) return false;
  return _orientedPorts(
    allTiles[next]!,
    rotations[next] ?? 0,
  ).contains(_opposite(direction));
}

String? _independentNeighbor(
  Map<String, dynamic> tile,
  String direction,
  Map<int, String> cells,
  int width,
) {
  final x = tile['x'] as int, y = tile['y'] as int;
  final cell = switch (direction) {
    'N' => y == 0 ? -1 : (y - 1) * width + x,
    'E' => x == width - 1 ? -1 : y * width + x + 1,
    'S' => (y + 1) * width + x,
    _ => x == 0 ? -1 : y * width + x - 1,
  };
  return cells[cell];
}

String _opposite(String direction) =>
    railDirections[(railDirections.indexOf(direction) + 2) % 4];
