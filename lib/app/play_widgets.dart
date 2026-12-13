import 'package:material_ui/material_ui.dart';

import '../ui/icons.dart';
import '../ui/kit.dart';
import 'effects.dart';
import 'page.dart';

void showRules(BuildContext context, String title, String rules) {
  showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: const Color(0x00000000),
      child: InkCard(
        padding: const EdgeInsets.all(18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$title rules', style: Pz.title(26)),
              const SizedBox(height: 8),
              for (final line in rules.split('\n'))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $line', style: Pz.text(15)),
                ),
              const SizedBox(height: 8),
              Center(
                child: InkButton(
                  label: 'Got it',
                  onTap: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Ink-splash reveal with stars stamped in one after another.
class WinOverlay extends StatelessWidget {
  const WinOverlay({
    super.key,
    required this.stars,
    required this.accent,
    required this.reducedMotion,
    required this.nextLabel,
    required this.onNext,
    required this.onReplay,
    required this.onLevels,
  });
  final int? stars;
  final Color accent;
  final bool reducedMotion;
  final String? nextLabel;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onLevels;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: reducedMotion ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 1600),
      builder: (context, t, _) {
        final rise = Curves.easeOutBack.transform((t * 2.2 - .5).clamp(0, 1));
        return Stack(
          alignment: Alignment.center,
          children: [
            // Fades in late so the finished board can be seen first.
            Positioned.fill(
              child: ColoredBox(
                color: Pz.paper.withValues(alpha: (t * 1.4 - .4).clamp(0, .72)),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: SplashPainter((t * 1.6 - .2).clamp(0, 1), accent),
              ),
            ),
            Transform.scale(
              scale: rise,
              child: SizedBox(
                width: 270,
                child: InkCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stars == null ? 'You know the ropes' : 'Solved!',
                        style: Pz.title(32),
                      ),
                      if (stars != null) ...[
                        const SizedBox(height: 8),
                        StarRow(
                          stars!,
                          size: 44,
                          progress: ((t - .45) / .55).clamp(0, 1),
                        ),
                      ],
                      const SizedBox(height: 14),
                      if (nextLabel != null)
                        InkButton(
                          label: nextLabel!,
                          onTap: onNext,
                          fill: accent,
                        ),
                      const SizedBox(height: 8),
                      InkButton(label: 'Replay', onTap: onReplay),
                      const SizedBox(height: 8),
                      InkButton(label: 'Levels', onTap: onLevels),
                    ],
                  ),
                ),
              ),
            ),
            if (!reducedMotion)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: ConfettiPainter(t, accent),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// Undo, redo, restart and hint under a level. A null action is greyed out.
class PlayBar extends StatelessWidget {
  const PlayBar({
    super.key,
    required this.onUndo,
    required this.onRedo,
    required this.onReset,
    required this.onHint,
    required this.hintsLeft,
  });
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;
  final VoidCallback? onReset;
  final VoidCallback? onHint;
  final int hintsLeft;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      GlyphButton(Glyph.undo, 'Undo', onUndo),
      GlyphButton(Glyph.redo, 'Redo', onRedo),
      GlyphButton(Glyph.reset, 'Reset', onReset),
      GlyphButton(Glyph.hint, 'Hint', onHint, badge: '$hintsLeft'),
    ],
  );
}
