import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/archive/tide_solver.dart';

void main() {
  test('all Tide asset levels are solvable with exact par', () {
    final json = jsonDecode(
      File('assets/archive/levels/tide.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final levels = json['levels'] as List<dynamic>;
    expect(levels, hasLength(30));
    for (final raw in levels) {
      final level = raw as Map<String, dynamic>;
      expect(solveTide(level), level['par'], reason: 'level ${level['id']}');
    }
  });
}
