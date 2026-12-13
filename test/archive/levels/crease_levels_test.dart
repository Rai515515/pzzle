import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/crease/crease_engine.dart';

import '../../../tool/archive/crease_solver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all Crease assets have exact solver par', () async {
    final raw = await rootBundle.loadString('assets/archive/levels/crease.json');
    final levels = (jsonDecode(raw) as Map<String, dynamic>)['levels'] as List;
    expect(levels, hasLength(30));
    for (final item in levels.cast<Map<String, dynamic>>()) {
      expect(solveCrease(item), item['par'], reason: 'level ${item['id']}');
      expect(
        item['maxFolds'],
        item['par'] + 2,
        reason: 'level ${item['id']} fold limit',
      );
      final state = CreaseEngine(item).initial();
      expect(state.lost, isFalse);
    }
  });
}
