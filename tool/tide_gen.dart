import 'dart:convert';
import 'dart:io';

import 'tide_solver.dart';

List<Map<String, dynamic>> generateTideLevels() => List.generate(30, (index) {
  final id = index + 1;
  final steps = 2 + index ~/ 8;
  final cells = List.filled(steps + 1, '.');
  cells[0] = 'P';
  cells[steps] = 'E';
  final heights = List.generate(steps + 1, (x) => x.clamp(0, 5)).join();
  final level = <String, dynamic>{
    'id': id,
    'w': steps + 1,
    'h': 1,
    'grid': [cells.join()],
    'heights': [heights],
    'riseEvery': 2,
    'par': steps,
  };
  final par = solveTide(level);
  if (par == null) throw StateError('Generated Tide level $id is unsolvable');
  level['par'] = par;
  return level;
});

void main(List<String> args) {
  final file = File('assets/levels/tide.json');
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
