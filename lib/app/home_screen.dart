import 'package:material_ui/material_ui.dart';

import '../core/game_ui.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import 'home_actions.dart';
import 'level_map_screen.dart';
import 'page.dart';
import 'poster_screen.dart';
import 'scope.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

/// The game grid.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.games});
  final List<GameUi<dynamic, dynamic>> games;

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    return PaperPage(
      title: 'Pzzle',
      back: false,
      actions: [
        GlyphButton(
          Glyph.settings,
          'Settings',
          () => Navigator.push(
            context,
            paperRoute<void>(context, const SettingsScreen()),
          ),
        ),
      ],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                const StarRow(3, size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${progress.totalStars} of ${games.length * 15}',
                    style: Pz.title(22),
                  ),
                ),
                InkButton(
                  label: 'Stats',
                  compact: true,
                  fill: Pz.paperDeep,
                  onTap: () => Navigator.push(
                    context,
                    paperRoute<void>(
                      context,
                      StatsScreen(games: games.length),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkButton(
                  label: 'Poster',
                  compact: true,
                  fill: Pz.paperDeep,
                  onTap: () => Navigator.push(
                    context,
                    paperRoute<void>(context, PosterScreen(games: games)),
                  ),
                ),
              ],
            ),
          ),
          HomeActions(games: games),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 20),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 250,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                mainAxisExtent:
                    160 + (MediaQuery.textScalerOf(context).scale(40) - 40),
              ),
              itemCount: games.length,
              itemBuilder: (context, i) => _Tile(game: games[i], seed: i),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.game, required this.seed});
  final GameUi<dynamic, dynamic> game;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final stars = progress.gameStars(game.id);
    final done = progress.complete(game.id);
    return Semantics(
      button: true,
      label: '${game.title}, $stars of 15 stars${done ? ', complete' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          paperRoute<void>(context, LevelMapScreen(game: game)),
        ),
        child: InkCard(
          seed: seed,
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ClipRect(child: game.vignette(context))),
              const SizedBox(height: 4),
              Text(
                game.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Pz.title(22),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$stars / 15 stars',
                      style: Pz.text(12, Pz.inkSoft),
                    ),
                  ),
                  if (done)
                    const CustomPaint(
                      size: Size(18, 18),
                      painter: GlyphPainter(Glyph.check, Pz.sage),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
