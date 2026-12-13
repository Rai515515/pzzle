import 'dart:convert';
import 'dart:io';

import '../../lib/archive/modes/weight_of_words/weight_of_words_engine.dart';
import 'weight_of_words_solver.dart';

Set<String> loadWords() =>
    File('assets/archive/words.txt')
        .readAsLinesSync()
        .map((word) => word.trim().toUpperCase())
        .where((word) => word.isNotEmpty)
        .toSet();

List<Map<String, dynamic>> generateWeightLevels(Set<String> dictionary) {
  final source = [
    'CAT',
    'DOG',
    'SUN',
    'MOON',
    'STAR',
    'TREE',
    'MOUSE',
    'HOUSE',
    'EARTH',
    'PLANE',
    'BIRD',
    'FISH',
    'STONE',
    'RIVER',
    'WATER',
    'APPLE',
    'BREAD',
    'HEART',
    'GREEN',
    'ORANGE',
  ];
  final levels = <Map<String, dynamic>>[];
  for (final word in source) {
    levels.add(_level(levels.length + 1, [word]));
  }
  const pairs = [
    ['CAT', 'DOG'],
    ['SUN', 'TREE'],
    ['MOON', 'STAR'],
    ['BIRD', 'FISH'],
    ['MOUSE', 'HOUSE'],
    ['EARTH', 'HEART'],
    ['PLANE', 'GREEN'],
    ['STONE', 'RIVER'],
    ['WATER', 'APPLE'],
    ['BREAD', 'CHAIR'],
  ];
  for (final pair in pairs) {
    levels.add(_level(levels.length + 1, pair));
  }
  for (final level in levels) {
    final par = solveWeightOfWords(level, dictionary);
    if (par == null)
      throw StateError(
        'Weight of Words level ${level['id']} has no valid solution',
      );
    level['par'] = par;
  }
  levels.sort((a, b) {
    final byPar = (a['par'] as int).compareTo(b['par'] as int);
    if (byPar != 0) return byPar;
    return (a['tray'] as List).join().compareTo((b['tray'] as List).join());
  });
  for (var i = 0; i < levels.length; i++) {
    levels[i]['id'] = i + 1;
  }
  return levels;
}

Map<String, dynamic> _level(int id, List<String> answers) => {
  'id': id,
  'tray': answers.expand((word) => word.split('')).toList(),
  'targets': answers.map(WeightOfWordsEngine.wordMass).toList(),
  'par': 0,
};

void main(List<String> args) {
  final file = File('assets/archive/levels/weight_of_words.json');
  final dictionary = loadWords();
  if (args.contains('--verify')) {
    final levels =
        ((jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['levels']
                as List)
            .cast<Map<String, dynamic>>();
    if (levels.length != 30)
      throw StateError(
        'Expected 30 Weight of Words levels, got ${levels.length}',
      );
    for (final level in levels) {
      final actual = solveWeightOfWords(level, dictionary);
      if (actual == null || actual != level['par'])
        throw StateError(
          'Weight level ${level['id']} par mismatch: ${level['par']} vs $actual',
        );
    }
    stdout.writeln('Verified ${levels.length} Weight of Words levels.');
    return;
  }
  file.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'mode': 'weight_of_words',
      'seed': 515515,
      'levels': generateWeightLevels(dictionary),
    }),
  );
  stdout.writeln('Generated 30 Weight of Words levels at ${file.path}.');
}
