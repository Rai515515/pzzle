import 'package:material_ui/material_ui.dart';

import '../core/game_ui.dart';
import '../core/level.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import 'page.dart';
import 'play_screen.dart';
import 'scope.dart';

/// Tutorial first, then five levels along a path.
class LevelMapScreen extends StatefulWidget {
  const LevelMapScreen({super.key, required this.game});
  final GameUi<dynamic, dynamic> game;

  @override
  State<LevelMapScreen> createState() => _LevelMapScreenState();
}

class _LevelMapScreenState extends State<LevelMapScreen> {
  late final Future<GamePack> _pack = loadPack(widget.game.id);

  void _open(GamePack pack, int level) {
    final page = widget.game.open<Widget>(
      <S, M>(GameUi<S, M> ui) =>
          PlayScreen<S, M>(game: ui, pack: pack, level: level),
    );
    Navigator.push(context, paperRoute<void>(context, page));
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final progress = AppScope.of(context).progress;
    return PaperPage(
      title: game.title,
      child: FutureBuilder<GamePack>(
        future: _pack,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Center(
              child: Text('Could not open this puzzle.', style: Pz.text(16)),
            );
          final pack = snapshot.data;
          if (pack == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            children: [
              SizedBox(height: 130, child: game.vignette(context)),
              const SizedBox(height: 6),
              Text(
                game.tagline,
                textAlign: TextAlign.center,
                style: Pz.title(22, Pz.inkSoft),
              ),
              const SizedBox(height: 14),
              InkButton(
                label: progress.tutorialDone(game.id)
                    ? 'Tutorial (replay)'
                    : 'Start the tutorial',
                fill: progress.tutorialDone(game.id)
                    ? Pz.paperDeep
                    : game.accent,
                onTap: () => _open(pack, 0),
              ),
              for (final level in pack.levels)
                Padding(
                  padding: EdgeInsets.only(
                    top: 14,
                    left: level.id.isEven ? 36 : 0,
                    right: level.id.isEven ? 0 : 36,
                  ),
                  child: _LevelStamp(
                    level: level,
                    stars: progress.stars(game.id, level.id),
                    unlocked: progress.unlocked(game.id, level.id),
                    accent: game.accent,
                    onTap: () => _open(pack, level.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LevelStamp extends StatelessWidget {
  const _LevelStamp({
    required this.level,
    required this.stars,
    required this.unlocked,
    required this.accent,
    required this.onTap,
  });
  final LevelData level;
  final int stars;
  final bool unlocked;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: unlocked,
    label:
        'Level ${level.id}, ${level.title}, ${unlocked ? '$stars stars' : 'locked'}',
    excludeSemantics: true,
    child: GestureDetector(
      onTap: unlocked ? onTap : null,
      child: Opacity(
        opacity: unlocked ? 1 : .55,
        child: InkCard(
          seed: level.id + 3,
          child: Row(
            children: [
              CustomPaint(
                size: const Size(44, 44),
                painter: _NumberPainter(
                  level.id,
                  unlocked ? accent : Pz.paperDeep,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(level.title, style: Pz.title(23))),
              if (unlocked)
                StarRow(stars, size: 17)
              else
                const CustomPaint(
                  size: Size(22, 22),
                  painter: GlyphPainter(Glyph.lock, Pz.inkSoft),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _NumberPainter extends CustomPainter {
  const _NumberPainter(this.n, this.fill);
  final int n;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    drawInked(
      canvas,
      inkCirclePath(c, size.width / 2 - 2, seed: n, amp: 1.5),
      fill,
      width: 2.2,
    );
    drawText(
      canvas,
      '$n',
      c,
      size.width * .55,
      color: fill.computeLuminance() > .35 ? Pz.ink : Pz.paper,
    );
  }

  @override
  bool shouldRepaint(_NumberPainter old) => old.n != n || old.fill != fill;
}
