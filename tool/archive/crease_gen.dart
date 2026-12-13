import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'crease_solver.dart';

List<Map<String, dynamic>> generateCreaseLevels() {
  final random = Random(515515);
  final levels = <Map<String, dynamic>>[];
  final signatures = <String>{};
  final buckets = <int, int>{};
  var attempts = 0;
  while (levels.length < 30 && attempts++ < 5000) {
    final width = 3 + random.nextInt(3);
    final height = 3 + random.nextInt(3);
    final cells = List.filled(width * height, '.');
    final pairs = 1 + random.nextInt(3);
    var valid = true;
    for (var pair = 0; pair < pairs; pair++) {
      final color = 'rgby'[pair];
      final free = [
        for (var i = 0; i < cells.length; i++)
          if (cells[i] == '.') i,
      ];
      if (free.length < 2) {
        valid = false;
        break;
      }
      cells[free.removeAt(random.nextInt(free.length))] = color;
      cells[free.removeAt(random.nextInt(free.length))] = color.toUpperCase();
    }
    if (!valid) continue;
    final grid = [
      for (var y = 0; y < height; y++)
        cells.sublist(y * width, (y + 1) * width).join(),
    ];
    final signature = '${width}x$height:${grid.join('/')}';
    if (!signatures.add(signature)) continue;
    final candidate = <String, dynamic>{
      'id': levels.length + 1,
      'w': width,
      'h': height,
      'grid': grid,
      'maxFolds': 8,
      'par': 0,
    };
    final par = solveCrease(candidate);
    if (par == null || par < 1 || par > 7) {
      signatures.remove(signature);
      continue;
    }
    final bucket = par <= 2
        ? 0
        : par <= 4
        ? 1
        : 2;
    final limit = bucket == 0
        ? 10
        : bucket == 1
        ? 12
        : 8;
    if ((buckets[bucket] ?? 0) >= limit) {
      signatures.remove(signature);
      continue;
    }
    candidate['par'] = par;
    candidate['maxFolds'] = par + 2;
    levels.add(candidate);
    buckets[bucket] = (buckets[bucket] ?? 0) + 1;
  }
  if (levels.length != 30 || buckets.length != 3) {
    throw StateError(
      'Could curate only ${levels.length}/30 Crease levels; difficulty buckets=$buckets',
    );
  }
  levels.sort((a, b) {
    final byPar = (a['par'] as int).compareTo(b['par'] as int);
    if (byPar != 0) return byPar;
    return (a['grid'] as List)
        .join('/')
        .compareTo((b['grid'] as List).join('/'));
  });
  for (var i = 0; i < levels.length; i++) {
    levels[i]['id'] = i + 1;
  }
  return levels;
}

void main(List<String> args) {
  final file = File('assets/archive/levels/crease.json');
  if (args.contains('--verify')) {
    final levels =
        ((jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
                as List)
            .cast<Map<String, dynamic>>();
    if (levels.length != 30)
      throw StateError('Expected 30 Crease levels, got ${levels.length}');
    for (final level in levels) {
      final actual = solveCrease(level);
      if (actual == null || actual != level['par']) {
        throw StateError(
          'Crease level ${level['id']} par mismatch: ${level['par']} vs $actual',
        );
      }
    }
    stdout.writeln('Verified ${levels.length} Crease levels.');
    return;
  }
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'crease',
      'seed': 515515,
      'levels': generateCreaseLevels(),
    }),
  );
  stdout.writeln('Generated 30 Crease levels at ${file.path}.');
}
