import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything saved on the device, as one JSON document.
class Progress extends ChangeNotifier {
  Progress([this._prefs]);
  static const _key = 'pzzle.progress.v1';
  static const startingHints = 3;

  final SharedPreferences? _prefs;
  final Map<String, Map<int, int>> _stars = {};
  final Set<String> _tutorials = {};
  int hints = startingHints;
  bool sound = true;
  bool haptics = true;
  bool reducedMotion = false;

  static Future<Progress> load() async {
    final p = Progress(await SharedPreferences.getInstance());
    p._read();
    return p;
  }

  void _read() {
    final raw = _prefs?.getString(_key);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      for (final e in (j['stars'] as Map<String, dynamic>).entries) {
        _stars[e.key] = {
          for (final s in (e.value as Map<String, dynamic>).entries)
            int.parse(s.key): s.value as int,
        };
      }
      _tutorials.addAll((j['tutorials'] as List).cast<String>());
      hints = j['hints'] as int;
      sound = j['sound'] as bool;
      haptics = j['haptics'] as bool;
      reducedMotion = j['reducedMotion'] as bool;
    } on Object {
      // A damaged save must never stop the app from opening.
    }
  }

  void _save() {
    _prefs?.setString(
      _key,
      jsonEncode({
        'stars': {
          for (final g in _stars.entries)
            g.key: {for (final l in g.value.entries) '${l.key}': l.value},
        },
        'tutorials': _tutorials.toList(),
        'hints': hints,
        'sound': sound,
        'haptics': haptics,
        'reducedMotion': reducedMotion,
      }),
    );
    notifyListeners();
  }

  int stars(String game, int level) => _stars[game]?[level] ?? 0;
  int gameStars(String game) =>
      _stars[game]?.values.fold<int>(0, (a, b) => a + b) ?? 0;
  int solvedCount(String game) => _stars[game]?.length ?? 0;
  int get totalStars => _stars.keys.fold(0, (a, g) => a + gameStars(g));
  bool complete(String game) => solvedCount(game) >= 5;
  bool tutorialDone(String game) => _tutorials.contains(game);
  bool unlocked(String game, int level) =>
      tutorialDone(game) && (level == 1 || stars(game, level - 1) > 0);

  void finishTutorial(String game) {
    _tutorials.add(game);
    _save();
  }

  /// Keeps the best result. A first 3-star finish earns one hint.
  bool record(String game, int level, int earned) {
    final previous = stars(game, level);
    final bonus = earned == 3 && previous < 3;
    if (bonus) hints++;
    if (earned > previous) (_stars[game] ??= {})[level] = earned;
    _save();
    return bonus;
  }

  bool useHint() {
    if (hints <= 0) return false;
    hints--;
    _save();
    return true;
  }

  void setSound(bool v) {
    sound = v;
    _save();
  }

  void setHaptics(bool v) {
    haptics = v;
    _save();
  }

  void setReducedMotion(bool v) {
    reducedMotion = v;
    _save();
  }

  void reset() {
    _stars.clear();
    _tutorials.clear();
    hints = startingHints;
    _save();
  }
}
