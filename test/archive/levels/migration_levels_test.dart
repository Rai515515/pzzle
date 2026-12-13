import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/archive/migration_solver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all Migration assets are solvable at exact par', () async {
    final raw = await rootBundle.loadString('assets/archive/levels/migration.json');
    final levels = (jsonDecode(raw) as Map<String, dynamic>)['levels'] as List;
    expect(levels, hasLength(30));
    for (final level in levels.cast<Map<String, dynamic>>()) {
      expect(
        solveMigration(level),
        level['par'],
        reason: 'level ${level['id']}',
      );
    }
  });
}
