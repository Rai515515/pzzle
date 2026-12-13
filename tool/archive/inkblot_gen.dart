import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../../lib/archive/modes/inkblot/inkblot_engine.dart';
import 'inkblot_solver.dart';

List<Map<String, dynamic>> generateInkblotLevels() => List.generate(30, (
  index,
) {
  final random = Random(515515 + index);
  const width = 6, height = 6;
  final grid = List.generate(
    height,
    (y) => List.generate(width, (x) {
      // A varied sparse wall field keeps each splash shape different while preserving paths.
      final border = x == 0 || y == 0 || x == width - 1 || y == height - 1;
      final wall = !border && random.nextInt(7) == 0;
      return wall ? '#' : '.';
    }).join(),
  );
  final strengths = [1 + index ~/ 10, 1 + (index ~/ 7) % 3];
  if (index >= 20) strengths.add(1 + index % 3);
  final inked = <int>{};
  final level = <String, dynamic>{
    'id': index + 1,
    'w': width,
    'h': height,
    'grid': grid,
    'drops': strengths,
    'par': strengths.length,
  };
  for (final strength in strengths) {
    final candidates = [
      for (var cell = 0; cell < width * height; cell++)
        if (!inked.contains(cell) && grid[cell ~/ width][cell % width] != '#')
          cell,
    ];
    if (candidates.isEmpty) throw StateError('No ink drop cell available');
    final start = candidates[random.nextInt(candidates.length)];
    inked.addAll(inkblotArea(grid, width, height, start, strength, inked));
  }
  level['grid'] = [
    for (var y = 0; y < height; y++)
      String.fromCharCodes([
        for (var x = 0; x < width; x++)
          inked.contains(y * width + x) ? 115 : grid[y][x].codeUnitAt(0),
      ]),
  ];
  final par = solveInkblot(level);
  if (par == null)
    throw StateError('Generated Inkblot level ${index + 1} is unsolvable');
  level['par'] = par;
  return level;
});

void main(List<String> args) {
  final file = File('assets/archive/levels/inkblot.json');
  if (args.contains('--verify')) {
    final levels =
        ((jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
                as List)
            .cast<Map<String, dynamic>>();
    if (levels.length != 30)
      throw StateError('Expected 30 Inkblot levels, got ${levels.length}');
    for (final level in levels) {
      final actual = solveInkblot(level);
      if (actual == null || actual != level['par'])
        throw StateError(
          'Inkblot ${level['id']} par mismatch: ${level['par']} vs $actual',
        );
    }
    stdout.writeln('Verified ${levels.length} Inkblot levels.');
    return;
  }
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'inkblot',
      'seed': 515515,
      'levels': generateInkblotLevels(),
    }),
  );
  stdout.writeln('Generated 30 Inkblot levels at ${file.path}.');
}
