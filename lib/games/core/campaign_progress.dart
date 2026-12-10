import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CampaignProgress {
  static const _schema = 1;
  const CampaignProgress();

  String _key(String gameId) => 'campaign_v$_schema.$gameId';
  String _tutorialKey(String gameId) => 'campaign_v$_schema.tutorial.$gameId';
  static const _settingsKey = 'campaign_v1.settings';

  Future<bool> get tutorialsDisabled async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool('$_settingsKey.tutorialsDisabled') ?? false;
  }

  Future<void> setTutorialsDisabled(bool disabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('$_settingsKey.tutorialsDisabled', disabled);
  }

  Future<bool> shouldShowTutorial(String gameId, {bool replay = false}) async {
    if (replay) return true;
    if (await tutorialsDisabled) return false;
    final preferences = await SharedPreferences.getInstance();
    return !(preferences.getBool(_tutorialKey(gameId)) ?? false);
  }

  Future<void> markTutorialSeen(String gameId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_tutorialKey(gameId), true);
  }

  Future<void> resetTutorial(String gameId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_tutorialKey(gameId));
  }

  Future<void> resetAll(List<String> gameIds) async {
    final preferences = await SharedPreferences.getInstance();
    for (final gameId in gameIds) {
      await preferences.remove(_key(gameId));
      await preferences.remove(_tutorialKey(gameId));
    }
  }

  Future<Map<int, int>> solved(String gameId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key(gameId));
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['schema'] != _schema) {
        return {};
      }
      final scores = decoded['solved'];
      if (scores is! Map<String, dynamic>) return {};
      return {
        for (final entry in scores.entries)
          if (int.tryParse(entry.key) case final level?)
            if (entry.value is int) level: entry.value as int,
      };
    } on FormatException {
      return {};
    }
  }

  Future<void> record(String gameId, int level, int moves) async {
    final scores = await solved(gameId);
    final old = scores[level];
    if (old != null && old <= moves) return;
    scores[level] = moves;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key(gameId),
      jsonEncode({
        'schema': _schema,
        'solved': {
          for (final item in scores.entries) '${item.key}': item.value,
        },
      }),
    );
  }
}
