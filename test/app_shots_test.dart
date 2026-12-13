import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/app/home_screen.dart';
import 'package:pzzle/app/level_map_screen.dart';
import 'package:pzzle/app/poster_screen.dart';
import 'package:pzzle/app/settings_screen.dart';
import 'package:pzzle/app/stats_screen.dart';
import 'package:pzzle/core/progress.dart';
import 'package:pzzle/games/registry.dart';

import 'support/shots.dart';

void main() {
  setUpAll(loadFonts);
  final progress = Progress()..reducedMotion = true;
  for (final game in allGames.take(4)) {
    progress.finishTutorial(game.id);
    for (var level = 1; level <= (game == allGames.first ? 5 : 2); level++) {
      progress.record(game.id, level, 3);
    }
  }
  final pages = {
    'home': HomeScreen(games: allGames),
    'levelmap': LevelMapScreen(game: allGames.first),
    'poster': PosterScreen(games: allGames),
    'settings': const SettingsScreen(),
    'stats': StatsScreen(games: allGames.length),
  };
  for (final entry in pages.entries) {
    testWidgets('${entry.key} screenshot', (tester) async {
      await snap(
        tester,
        entry.value,
        'docs/screens/app/${entry.key}.png',
        progress: progress,
        games: allGames,
      );
    });
  }
}
