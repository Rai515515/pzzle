import 'dart:convert';
import 'dart:io';

import 'reverse_domino_solver.dart';

List<Map<String, dynamic>> generateReverseDominoLevels() =>
    List.generate(30, (index) {
      final id = index + 1;
      final branches =
          [
            for (var forward = 1; forward <= 4; forward++)
              for (var up = 1; up <= 4; up++)
                for (var down = 1; down <= 4; down++) [forward, up, down],
          ]..sort((a, b) {
            final bySize = (a[0] + a[1] + a[2]).compareTo(b[0] + b[1] + b[2]);
            return bySize != 0 ? bySize : a.join(',').compareTo(b.join(','));
          });
      final [forward, up, down] = branches[index];
      const center = 5;
      final pattern = <Map<String, Object>>[
        {'x': center, 'y': center, 'dir': 'right'},
        for (var step = 1; step <= forward; step++)
          {'x': center + step, 'y': center, 'dir': 'right'},
        for (var step = 1; step <= up; step++)
          {'x': center, 'y': center - step, 'dir': 'up'},
        for (var step = 1; step <= down; step++)
          {'x': center, 'y': center + step, 'dir': 'down'},
      ];
      final walls = List.generate(
        11,
        (y) => List.generate(
          11,
          (x) => x == 0 || y == 0 || x == 10 || y == 10 ? '#' : '.',
        ).join(),
      );
      final level = <String, dynamic>{
        'id': id,
        'w': 11,
        'h': 11,
        'grid': walls,
        'plain': forward + up + down,
        'split': 1,
        'pattern': pattern,
        'par': 2,
      };
      final par = solveReverseDomino(level);
      if (par == null)
        throw StateError('Generated Reverse Domino level $id is unsolvable');
      level['par'] = par;
      return level;
    });

void main(List<String> args) {
  final file = File('assets/archive/levels/reverse_domino.json');
  if (args.contains('--verify')) {
    final levels =
        (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
            as List<dynamic>;
    if (levels.length != 30)
      throw StateError(
        'Expected 30 Reverse Domino levels, got ${levels.length}',
      );
    for (final raw in levels) {
      final level = raw as Map<String, dynamic>;
      final actual = solveReverseDomino(level);
      if (actual == null || actual != level['par']) {
        throw StateError(
          'Reverse Domino level ${level['id']} par is ${level['par']}, solver found $actual',
        );
      }
    }
    stdout.writeln('Verified ${levels.length} Reverse Domino levels.');
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'reverse_domino',
      'seed': 515515,
      'levels': generateReverseDominoLevels(),
    }),
  );
  stdout.writeln('Generated 30 Reverse Domino levels at ${file.path}.');
}
