import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressStore {
  static const _channel = MethodChannel('com.rai515515.pzzle/preferences');
  final Map<String, String> _memory = {};

  Future<Map<int, int>> solved(String mode) async {
    final raw = await _read('progress_$mode');
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final solved = decoded['solved'] as Map<String, dynamic>? ?? {};
    return solved.map((key, value) => MapEntry(int.parse(key), value as int));
  }

  Future<void> record(String mode, int level, int moves) async {
    final scores = await solved(mode);
    final best = scores[level];
    if (best != null && best <= moves) return;
    scores[level] = moves;
    await _write(
      'progress_$mode',
      jsonEncode({
        'solved': scores.map((key, value) => MapEntry('$key', value)),
      }),
    );
  }

  Future<bool> setting(String key, {bool fallback = true}) async {
    final raw = await _read('setting_$key');
    return raw == null ? fallback : raw == 'true';
  }

  Future<void> setSetting(String key, bool value) =>
      _write('setting_$key', '$value');

  Future<void> reset() async {
    for (final key in [
      'tide',
      'echo_steps',
      'crease',
      'inkblot',
      'weight_of_words',
      'migration',
      'lag',
      'reverse_domino',
    ]) {
      await _remove('progress_$key');
    }
  }

  Future<String?> _read(String key) async {
    if (kIsWeb) return (await SharedPreferences.getInstance()).getString(key);
    try {
      return await _channel.invokeMethod<String>('getString', {'key': key});
    } on MissingPluginException {
      return _memory[key];
    }
  }

  Future<void> _write(String key, String value) async {
    if (kIsWeb) {
      await (await SharedPreferences.getInstance()).setString(key, value);
      return;
    }
    try {
      await _channel.invokeMethod<void>('setString', {
        'key': key,
        'value': value,
      });
    } on MissingPluginException {
      _memory[key] = value;
    }
  }

  Future<void> _remove(String key) async {
    if (kIsWeb) {
      await (await SharedPreferences.getInstance()).remove(key);
      return;
    }
    try {
      await _channel.invokeMethod<void>('remove', {'key': key});
    } on MissingPluginException {
      _memory.remove(key);
    }
  }
}
