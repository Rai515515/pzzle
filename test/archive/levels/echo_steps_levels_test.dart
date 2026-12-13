import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/archive/echo_steps_solver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all Echo Steps assets solve at exact par', () async {
    final raw = await rootBundle.loadString('assets/archive/levels/echo_steps.json');
    final levels = (jsonDecode(raw) as Map<String, dynamic>)['levels'] as List;
    expect(levels, hasLength(30));
    for (final level in levels.cast<Map<String, dynamic>>()) {
      expect(
        solveEchoSteps(level),
        level['par'],
        reason: 'level ${level['id']}',
      );
    }
  });
}
