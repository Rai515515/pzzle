import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A level left half way: enough to rebuild the attempt.
class SavedLevel {
  const SavedLevel(this.moves, this.mistakes);
  final List<Object?> moves;
  final int mistakes;
}

/// Everything saved on the device, as one JSON document.
class Progress extends ChangeNotifier {
  Progress([this._prefs]);
  static const _key = 'pzzle.progress.v1';
  static const hintsPerLevel = 3;

  final SharedPreferences? _prefs;
  final Map<String, Map<int, int>> _stars = {};
  final Set<String> _tutorials = {};
  final Map<String, SavedLevel> _saves = {};
  final Map<String, int> _hints = {};
  String? _last;
  int? _dailyDay;
  int _streak = 0;
  int bestStreak = 0;
  int playedMs = 0;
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
      sound = j['sound'] as bool;
      haptics = j['haptics'] as bool;
      reducedMotion = j['reducedMotion'] as bool;
      // Keys added after version 1.0 are all optional.
      final saves = j['saves'] as Map<String, dynamic>? ?? const {};
      for (final e in saves.entries) {
        final v = e.value as Map<String, dynamic>;
        _saves[e.key] = SavedLevel(v['m'] as List<dynamic>, v['x'] as int);
      }
      _hints.addAll(
        (j['levelHints'] as Map<String, dynamic>? ?? const {}).cast(),
      );
      _last = j['last'] as String?;
      _dailyDay = j['dailyDay'] as int?;
      _streak = j['streak'] as int? ?? 0;
      bestStreak = j['bestStreak'] as int? ?? 0;
      playedMs = j['playedMs'] as int? ?? 0;
    } on Object {
      // A damaged save must never stop the app from opening.
    }
  }

  void _write() {
    _prefs?.setString(
      _key,
      jsonEncode({
        'stars': {
          for (final g in _stars.entries)
            g.key: {for (final l in g.value.entries) '${l.key}': l.value},
        },
        'tutorials': _tutorials.toList(),
        'sound': sound,
        'haptics': haptics,
        'reducedMotion': reducedMotion,
        'saves': {
          for (final s in _saves.entries)
            s.key: {'m': s.value.moves, 'x': s.value.mistakes},
        },
        'levelHints': _hints,
        'last': _last,
        'dailyDay': _dailyDay,
        'streak': _streak,
        'bestStreak': bestStreak,
        'playedMs': playedMs,
      }),
    );
  }

  void _save() {
    _write();
    notifyListeners();
  }

  int stars(String game, int level) => _stars[game]?[level] ?? 0;
  int gameStars(String game) =>
      _stars[game]?.values.fold<int>(0, (a, b) => a + b) ?? 0;
  int solvedCount(String game) => _stars[game]?.length ?? 0;
  int get totalSolved => _stars.values.fold(0, (a, g) => a + g.length);
  int get totalStars => _stars.keys.fold(0, (a, g) => a + gameStars(g));
  bool complete(String game) => solvedCount(game) >= 5;
  bool tutorialDone(String game) => _tutorials.contains(game);

  /// Level 1 is open; each later one opens once all before it are cleared.
  bool unlocked(String game, int level) =>
      stars(game, level) > 0 ||
      [for (var l = 1; l < level; l++) l].every((l) => stars(game, l) > 0);

  void finishTutorial(String game) {
    _tutorials.add(game);
    _save();
  }

  /// Keeps the best result and forgets the finished attempt.
  void record(String game, int level, int earned) {
    if (earned > stars(game, level)) (_stars[game] ??= {})[level] = earned;
    final slot = '$game:$level';
    _saves.remove(slot);
    _hints.remove(slot);
    if (_last == slot) _last = null;
    _save();
  }

  int hintsUsed(String game, int level) => _hints['$game:$level'] ?? 0;
  int hintsLeft(String game, int level) =>
      max(0, hintsPerLevel - hintsUsed(game, level));

  bool useHint(String game, int level) {
    if (hintsLeft(game, level) <= 0) return false;
    _hints['$game:$level'] = hintsUsed(game, level) + 1;
    _save();
    return true;
  }

  SavedLevel? saved(String game, int level) => _saves['$game:$level'];

  /// The most recently played unfinished level.
  ({String game, int level})? get resumable {
    final last = _last;
    if (last == null || !_saves.containsKey(last)) return null;
    final at = last.lastIndexOf(':');
    return (
      game: last.substring(0, at),
      level: int.parse(last.substring(at + 1)),
    );
  }

  void saveLevel(String game, int level, List<Object?> moves, int mistakes) {
    final slot = '$game:$level';
    if (moves.isEmpty && mistakes == 0) {
      _saves.remove(slot);
      if (_last == slot) _last = null;
    } else {
      _saves[slot] = SavedLevel(moves, mistakes);
      _last = slot;
    }
    _save();
  }

  /// Silent: it is also called while a screen is being torn down.
  void addPlayed(int ms) {
    if (ms <= 0) return;
    playedMs += ms;
    _write();
  }

  bool dailyDone(int day) => _dailyDay == day;

  /// The run of days, still alive if yesterday's puzzle was solved.
  int streak(int day) =>
      _dailyDay != null && day - _dailyDay! <= 1 ? _streak : 0;

  void completeDaily(int day) {
    if (_dailyDay != null && day <= _dailyDay!) return;
    _streak = streak(day) + 1;
    bestStreak = max(bestStreak, _streak);
    _dailyDay = day;
    _save();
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
    _saves.clear();
    _hints.clear();
    _last = null;
    _dailyDay = null;
    _streak = 0;
    bestStreak = 0;
    playedMs = 0;
    _save();
  }
}
