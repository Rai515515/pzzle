import 'package:flutter/widgets.dart';

import '../core/game_ui.dart';
import '../ui/hand.dart';
import 'effects.dart';

/// The board and everything laid over it: hand, tap ring, shake and swell.
class BoardStage<S, M> extends StatelessWidget {
  const BoardStage({
    super.key,
    required this.game,
    required this.state,
    required this.play,
    required this.highlight,
    required this.solved,
    required this.still,
    required this.shake,
    required this.handStep,
    required this.ring,
    required this.ringAt,
    required this.onDown,
    required this.onUp,
  });
  final GameUi<S, M> game;
  final S state;
  final bool Function(M move) play;
  final M? highlight;
  final bool solved;
  final bool still;
  final int shake;

  /// The tutorial step the hand is showing, or null for no hand.
  final int? handStep;
  final int ring;
  final Offset ringAt;
  final void Function(Offset at) onDown;
  final void Function(Offset at) onUp;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Pulse(
      active: solved && !still,
      child: Shaker(
        trigger: shake,
        enabled: !still,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Listener(
                  onPointerDown: (e) => onDown(e.localPosition),
                  onPointerUp: (e) => onUp(e.localPosition),
                  child: game.buildBoard(
                    context,
                    BoardArgs<S, M>(
                      state: state,
                      play: play,
                      highlight: highlight,
                      solved: solved,
                      reducedMotion: still,
                    ),
                  ),
                ),
              ),
              if (ring > 0 && !still)
                Positioned.fill(
                  child: TapRing(trigger: ring, at: ringAt),
                ),
              if (handStep != null)
                Positioned.fill(
                  child: HandOverlay(
                    key: ValueKey<int>(handStep!),
                    path: game.handPath(state, highlight as M, box.biggest),
                    reducedMotion: still,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
