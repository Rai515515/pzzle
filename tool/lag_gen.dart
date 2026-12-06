import 'dart:convert';
import 'dart:io';

import 'lag_solver.dart';

List<Map<String, dynamic>> generateLagLevels() => List.generate(30, (index) {
  final id = index + 1;
  final distance = 2 + index ~/ 8;
  final cells = List.filled(distance + 1, '.');
  cells[0] = 'P';
  cells[distance] = 'E';
  final level = <String, dynamic>{
    'id': id,
    'w': cells.length,
    'h': 1,
    'grid': [cells.join()],
    'guards': <Map<String, Object>>[],
    'par': distance + 2,
  };
  final par = solveLag(level);
  if (par == null) throw StateError('Generated Lag level $id is unsolvable');
  level['par'] = par;
  return level;
});

void main(List<String> args) {
  final file = File('assets/levels/lag.json');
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
