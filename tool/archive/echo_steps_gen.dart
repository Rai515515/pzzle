import 'dart:convert';
import 'dart:io';

import 'echo_steps_solver.dart';

String _row(int width, List<(int, String)> marks) {
  final cells = List.filled(width, '.');
  cells[0] = '#';
  cells[width - 1] = '#';
  for (final (x, value) in marks) {
    cells[x] = value;
  }
  return '#${cells.sublist(1, width - 1).join()}#';
}

List<Map<String, dynamic>> generateEchoStepsLevels() => List.generate(30, (i) {
  final id = i + 1;
  final doubleDoor = id > 15;
  final j = id - 16;
  final firstDistance = doubleDoor ? 2 + j ~/ 5 : 1 + i ~/ 3;
  final secondDistance = doubleDoor ? firstDistance + 3 + j % 5 : 0;
  final a = 1 + firstDistance;
  final width = doubleDoor ? secondDistance + 4 : firstDistance + 5 + i % 3;
  const p = 1;
  final marks = <(int, String)>[(p, 'P'), (a, 'a')];
  if (doubleDoor) {
    marks.add((a + 1, 'A'));
    marks.add((secondDistance, 'b'));
    marks.add((secondDistance + 1, 'B'));
  } else {
    marks.add((a + 1, 'A'));
    marks.add((width - 2, 'E'));
  }
  if (doubleDoor) marks.add((width - 2, 'E'));
  final level = <String, dynamic>{
    'id': id,
    'w': width,
    'h': 3,
    'grid': ['#' * width, _row(width, marks), '#' * width],
    'runs': doubleDoor ? 3 : 2,
    'T': doubleDoor ? secondDistance + 2 : firstDistance + 4,
    'par': 0,
  };
  final par = solveEchoSteps(level);
  if (par == null)
    throw StateError('Generated Echo Steps level $id is unsolvable');
  level['par'] = par;
  return level;
});

void main(List<String> args) {
  final file = File('assets/archive/levels/echo_steps.json');
  if (args.contains('--verify')) {
    final levels =
        ((jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
                as List)
            .cast<Map<String, dynamic>>();
    if (levels.length != 30)
      throw StateError('Expected 30 Echo Steps levels, got ${levels.length}');
    for (final level in levels) {
      final actual = solveEchoSteps(level);
      if (actual == null || actual != level['par']) {
        throw StateError(
          'Echo Steps level ${level['id']} par mismatch: ${level['par']} vs $actual',
        );
      }
    }
    stdout.writeln('Verified ${levels.length} Echo Steps levels.');
    return;
  }
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'echo_steps',
      'seed': 515515,
      'levels': generateEchoStepsLevels(),
    }),
  );
  stdout.writeln('Generated 30 Echo Steps levels at ${file.path}.');
}
