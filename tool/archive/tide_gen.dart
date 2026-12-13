import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'tide_solver.dart';

List<Map<String, dynamic>> generateTideLevels() {
  final random = Random(515515);
  final levels = <Map<String, dynamic>>[];
  final seen = <String>{};
  var attempt = 0;
  while (levels.length < 30 && attempt++ < 2000) {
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
    final signature = path.join(',');
    if (!seen.add(signature)) continue;
    final cells = List.generate(height, (_) => List.filled(width, '#'));
    final heights = List.generate(height, (_) => List.filled(width, '0'));
    for (var step = 0; step < path.length; step++) {
      final cell = path[step];
      final x = cell % width, y = cell ~/ width;
      cells[y][x] = step == 0
          ? 'P'
          : step == pathLength
          ? 'E'
          : '.';
      heights[y][x] = (step ~/ 2).clamp(0, 5).toString();
    }
    final level = <String, dynamic>{
      'id': levels.length + 1,
      'w': width,
      'h': height,
      'grid': cells.map((row) => row.join()).toList(),
      'heights': heights.map((row) => row.join()).toList(),
      'riseEvery': 2,
      'par': 0,
    };
    final par = solveTide(level);
    if (par == null || par < pathLength) {
      seen.remove(signature);
      continue;
    }
    level['par'] = par;
    levels.add(level);
  }
  if (levels.length != 30)
    throw StateError('Could generate only ${levels.length}/30 Tide levels');
  return levels;
}

void main(List<String> args) {
  final file = File('assets/archive/levels/tide.json');
  if (args.contains('--verify')) {
    final levels =
        (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
            as List<dynamic>;
    if (levels.length != 30)
      throw StateError('Expected 30 Tide levels, got ${levels.length}');
    for (final raw in levels) {
      final level = raw as Map<String, dynamic>;
      final actual = solveTide(level);
      if (actual == null || actual != level['par']) {
        throw StateError(
          'Tide level ${level['id']} par is ${level['par']}, solver found $actual',
        );
      }
    }
    stdout.writeln('Verified ${levels.length} Tide levels.');
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(
    const JsonEncoder.withIndent(
      '  ',
    ).convert({'mode': 'tide', 'seed': 515515, 'levels': generateTideLevels()}),
  );
  stdout.writeln('Generated 30 Tide levels at ${file.path}.');
}
