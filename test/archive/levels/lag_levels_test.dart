import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/archive/lag_solver.dart';

void main() {
  test('all Lag asset levels are solvable with exact par', () {
    final data = jsonDecode(
      File('assets/archive/levels/lag.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final levels = data['levels'] as List<dynamic>;
    expect(levels, hasLength(30));
    for (final raw in levels) {
      final level = raw as Map<String, dynamic>;
      expect(solveLag(level), level['par'], reason: 'level ${level['id']}');
    }
  });
}
