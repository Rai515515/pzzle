import 'dart:convert';

import 'package:flutter/services.dart';

class LevelLoader {
  static final Map<String, List<Map<String, dynamic>>> _cache = {};

  static Future<List<Map<String, dynamic>>> levels(String mode) async {
    if (_cache.containsKey(mode)) return _cache[mode]!;
    final text = await rootBundle.loadString(
      'assets/archive/levels/$mode.json',
    );
    final data = jsonDecode(text) as Map<String, dynamic>;
    final levels = (data['levels'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    if (mode == 'weight_of_words') {
      final dictionary =
          (await rootBundle.loadString('assets/archive/words.txt'))
              .split('\n')
              .map((word) => word.trim().toUpperCase())
              .where((word) => word.isNotEmpty)
              .toList(growable: false);
      for (final level in levels) {
        level['dictionary'] = dictionary;
      }
    }
    _cache[mode] = levels;
    return levels;
  }
}
