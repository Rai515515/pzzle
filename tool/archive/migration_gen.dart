import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'migration_solver.dart';

List<Map<String, dynamic>> generateMigrationLevels() {
  final random = Random(515515);
  final levels = <Map<String, dynamic>>[];
  final seen = <String>{};
  var attempt = 0;
  while (levels.length < 30 && attempt++ < 3000) {
    const width = 6, height = 6;
    final followers = 1 + (levels.length ~/ 10);
    final delay = 1 + ((levels.length ~/ 5) % 2);
    final wantedMoves = followers * delay + 1 + random.nextInt(5 + followers);
    final path = <int>[width + 1];
    for (var step = 0; step < wantedMoves; step++) {
      final current = path.last;
      final x = current % width, y = current ~/ width;
      final options = <int>[
        if (x > 1) current - 1,
        if (x < width - 2) current + 1,
        if (y > 1) current - width,
        if (y < height - 2) current + width,
      ]..shuffle(random);
      path.add(options.first);
    }
    final birds = <int>[path.last];
    for (var i = 1; i <= followers; i++) {
      final index = path.length - 1 - i * delay;
      birds.add(index >= 0 ? path[index] : path.first);
    }
    if (birds.toSet().length != birds.length) continue;
    final walls = <int>{};
    for (var cell = width + 1; cell < width * (height - 1); cell++) {
      if (!path.contains(cell) && random.nextInt(6) == 0) walls.add(cell);
    }
    final grid = <String>[];
    for (var y = 0; y < height; y++) {
      grid.add(
        List.generate(width, (x) {
          final cell = y * width + x;
          if (cell == width + 1) return 'N';
          return walls.contains(cell) ||
                  x == 0 ||
                  y == 0 ||
                  x == width - 1 ||
                  y == height - 1
              ? '#'
              : '.';
        }).join(),
      );
    }
    final targets = birds.toSet().toList()..sort();
    final signature =
        '$followers/$delay/${grid.join('/')}/${targets.join(',')}';
    if (!seen.add(signature)) continue;
    final level = <String, dynamic>{
      'id': levels.length + 1,
      'w': width,
      'h': height,
      'grid': grid,
      'followers': followers,
      'delay': delay,
      'targets': [
        for (final cell in targets) [cell % width, cell ~/ width],
      ],
      'par': 0,
    };
    final par = solveMigration(level);
    if (par == null || par < 2 || par > 18) {
      seen.remove(signature);
      continue;
    }
    level['par'] = par;
    levels.add(level);
  }
  if (levels.length != 30)
    throw StateError(
      'Could generate only ${levels.length}/30 Migration levels',
    );
  levels.sort((a, b) {
    final byPar = (a['par'] as int).compareTo(b['par'] as int);
    if (byPar != 0) return byPar;
    return jsonEncode(a['targets']).compareTo(jsonEncode(b['targets']));
  });
  for (var i = 0; i < levels.length; i++) {
    levels[i]['id'] = i + 1;
  }
  return levels;
}

void main(List<String> args) {
  final file = File('assets/archive/levels/migration.json');
  if (args.contains('--verify')) {
    final levels =
        ((jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
                as List)
            .cast<Map<String, dynamic>>();
    if (levels.length != 30)
      throw StateError('Expected 30 Migration levels, got ${levels.length}');
    for (final level in levels) {
      final actual = solveMigration(level);
      if (actual == null || actual != level['par'])
        throw StateError(
          'Migration ${level['id']} par mismatch: ${level['par']} vs $actual',
        );
    }
    stdout.writeln('Verified ${levels.length} Migration levels.');
    return;
  }
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'migration',
      'seed': 515515,
      'levels': generateMigrationLevels(),
    }),
  );
  stdout.writeln('Generated 30 Migration levels at ${file.path}.');
}
