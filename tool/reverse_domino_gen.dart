import 'dart:convert';
import 'dart:io';

import 'reverse_domino_solver.dart';

List<Map<String, dynamic>> generateReverseDominoLevels() =>
    List.generate(30, (index) {
      final id = index + 1;
      final x = 1 + id % 3;
      final y = 1 + (id ~/ 3) % 3;
      final candidates = <String>[];
      if (y > 1) candidates.add('up');
      if (x > 1) candidates.add('left');
      if (x < 3) candidates.add('right');
      if (y < 3) candidates.add('down');
      final dir = candidates[id % candidates.length];
      final level = <String, dynamic>{
        'id': id,
        'w': 5,
        'h': 5,
        'grid': ['#####', '#...#', '#...#', '#...#', '#####'],
        'plain': 1,
        'split': 0,
        'pattern': [
          {'x': x, 'y': y, 'dir': dir},
        ],
        'par': 2,
      };
      final par = solveReverseDomino(level);
      if (par == null)
        throw StateError('Generated Reverse Domino level $id is unsolvable');
      level['par'] = par;
      return level;
    });

void main(List<String> args) {
  final file = File('assets/levels/reverse_domino.json');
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
