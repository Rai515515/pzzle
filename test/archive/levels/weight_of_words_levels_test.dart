import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/archive/weight_of_words_solver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all word puzzles have a dictionary solution at exact par', () async {
    final levelText = await rootBundle.loadString(
      'assets/archive/levels/weight_of_words.json',
    );
    final wordText = await rootBundle.loadString('assets/archive/words.txt');
    final dictionary = wordText
        .split('\n')
        .map((w) => w.trim().toUpperCase())
        .where((w) => w.isNotEmpty)
        .toSet();
    final levels =
        (jsonDecode(levelText) as Map<String, dynamic>)['levels'] as List;
    expect(levels, hasLength(30));
    for (final level in levels.cast<Map<String, dynamic>>()) {
      expect(
        solveWeightOfWords(level, dictionary),
        level['par'],
        reason: 'level ${level['id']}',
      );
    }
  });
}
