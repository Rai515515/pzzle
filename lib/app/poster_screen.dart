import 'package:material_ui/material_ui.dart';

import '../core/game_ui.dart';
import '../ui/kit.dart';
import 'page.dart';
import 'scope.dart';

/// The collection reward: a tile is revealed when its game is finished.
class PosterScreen extends StatelessWidget {
  const PosterScreen({super.key, required this.games});
  final List<GameUi<dynamic, dynamic>> games;

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final done = games.where((g) => progress.complete(g.id)).length;
    return PaperPage(
      title: 'My poster',
      child: Column(
        children: [
          Text(
            '$done of ${games.length} tiles  ·  ${progress.totalStars} stars',
            style: Pz.title(22, Pz.inkSoft),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: InkCard(
                fill: Pz.paperDeep,
                seed: 9,
                padding: const EdgeInsets.all(10),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final rows = (games.length / 4).ceil().clamp(1, 99);
                    return GridView.count(
                      crossAxisCount: 4,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio:
                          ((box.maxWidth - 18) / 4) /
                          ((box.maxHeight - 6 * (rows - 1)) / rows),
                      children: [
                        for (var i = 0; i < games.length; i++)
                          _PosterTile(
                            game: games[i],
                            seed: i,
                            revealed: progress.complete(games[i].id),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterTile extends StatelessWidget {
  const _PosterTile({
    required this.game,
    required this.seed,
    required this.revealed,
  });
  final GameUi<dynamic, dynamic> game;
  final int seed;
  final bool revealed;

  @override
  Widget build(BuildContext context) => Semantics(
    label: revealed
        ? '${game.title} tile'
        : 'Hidden tile: finish ${game.title}',
    excludeSemantics: true,
    child: CustomPaint(
      foregroundPainter: _FramePainter(seed, revealed),
      child: ClipRect(
        child: revealed
            ? ColoredBox(color: Pz.paper, child: game.vignette(context))
            : ColoredBox(
                color: Pz.paper,
                child: Center(
                  child: Text('?', style: Pz.title(30, Pz.inkSoft)),
                ),
              ),
      ),
    ),
  );
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.seed, this.revealed);
  final int seed;
  final bool revealed;

  @override
  void paint(Canvas canvas, Size size) {
    if (!revealed)
      drawHatch(
        canvas,
        (Offset.zero & size).deflate(2),
        gap: 11,
        color: const Color(0x222B2622),
      );
    canvas.drawPath(
      inkRectPath(Offset.zero & size, seed: seed + 20, radius: 3),
      inkStroke(2),
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.revealed != revealed;
}
