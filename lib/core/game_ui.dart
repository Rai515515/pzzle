import 'package:material_ui/material_ui.dart';

import 'engine.dart';
import 'stars.dart';

export 'engine.dart';
export 'stars.dart';

class BoardArgs<S, M> {
  const BoardArgs({
    required this.state,
    required this.play,
    required this.highlight,
    required this.solved,
    required this.reducedMotion,
  });
  final S state;

  /// False for an illegal move; the shell already shakes the board.
  final bool Function(M move) play;
  final M? highlight;
  final bool solved;
  final bool reducedMotion;
}

/// Everything the shell needs to run one game.
abstract class GameUi<S, M> {
  const GameUi();

  String get id;
  String get title;
  String get tagline;

  /// Short rules for the help sheet, one rule per line.
  String get rules;
  GameKind get kind;
  Color get accent;
  PuzzleEngine<S, M> get engine;

  Widget vignette(BuildContext context);
  Widget buildBoard(BuildContext context, BoardArgs<S, M> args);

  /// Where the tutorial hand taps (1 point) or drags (2+ points), in the
  /// coordinates of a board of [size].
  List<Offset> handPath(S state, M move, Size size);

  /// Keeps the generic types intact when called on a `GameUi<dynamic, dynamic>`.
  R open<R>(R Function<A, B>(GameUi<A, B> ui) f) => f<S, M>(this);
}
