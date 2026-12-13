import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'lag_solver.dart';

List<Map<String, dynamic>> generateLagLevels() {
  final random = Random(515515);
  final levels = <Map<String, dynamic>>[];
  final seen = <String>{};
  var attempt = 0;
  while (levels.length < 30 && attempt++ < 3000) {
    const width = 7, height = 7;
    final pathLength = 3 + levels.length ~/ 4;
    final path = <int>[width + 1];
    while (path.length <= pathLength) {
      final current = path.last;
      final x = current % width, y = current ~/ width;
      final options = <int>[
        if (x > 1 && !path.contains(current - 1)) current - 1,
        if (x < width - 2 && !path.contains(current + 1)) current + 1,
        if (y > 1 && !path.contains(current - width)) current - width,
        if (y < height - 2 && !path.contains(current + width)) current + width,
      ]..shuffle(random);
      if (options.isEmpty) break;
      path.add(options.first);
    }
    if (path.length != pathLength + 1) continue;
    final spikeOptions = [for (var i = 1; i < pathLength; i++) i];
    final spikeIndex = spikeOptions[random.nextInt(spikeOptions.length)];
    final grid = List.generate(height, (_) => List.filled(width, '#'));
    for (var i = 0; i < path.length; i++) {
      final cell = path[i], x = cell % width, y = cell ~/ width;
      grid[y][x] = i == 0
          ? 'P'
          : i == pathLength
          ? 'E'
          : i == spikeIndex
          ? '^'
          : '.';
    }
    final guards = <Map<String, Object>>[];
    if (levels.length >= 20) {
      final guardAt = 1 + random.nextInt(pathLength - 1);
      final a = path[guardAt], b = path[guardAt + 1];
      guards.add({
        'path': [
          [a % width, a ~/ width],
          [b % width, b ~/ width],
        ],
      });
    }
    final signature =
        '${grid.map((row) => row.join()).join('/')}:${jsonEncode(guards)}';
    if (!seen.add(signature)) continue;
    final level = <String, dynamic>{
      'id': levels.length + 1,
      'w': width,
      'h': height,
      'grid': grid.map((row) => row.join()).toList(),
      'guards': guards,
      'par': 0,
    };
    final par = solveLag(level);
    if (par == null || par < pathLength + 2) {
      seen.remove(signature);
      continue;
    }
    level['par'] = par;
    levels.add(level);
  }
  if (levels.length != 30)
    throw StateError('Could generate only ${levels.length}/30 Lag levels');
  return levels;
}

void main(List<String> args) {
  final file = File('assets/archive/levels/lag.json');
  if (args.contains('--verify')) {
    final levels =
        (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
            as List<dynamic>;
    if (levels.length != 30)
      throw StateError('Expected 30 Lag levels, got ${levels.length}');
    for (final raw in levels) {
      final level = raw as Map<String, dynamic>;
      final actual = solveLag(level);
      if (actual == null || actual != level['par']) {
        throw StateError(
          'Lag level ${level['id']} par is ${level['par']}, solver found $actual',
        );
      }
    }
    stdout.writeln('Verified ${levels.length} Lag levels.');
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(
    const JsonEncoder.withIndent(
      '  ',
    ).convert({'mode': 'lag', 'seed': 515515, 'levels': generateLagLevels()}),
  );
  stdout.writeln('Generated 30 Lag levels at ${file.path}.');
}
