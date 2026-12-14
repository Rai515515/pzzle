import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class RiverUi extends GameUi<RiverState, int> {
  const RiverUi();

  @override
  String get id => 'river';
  @override
  String get title => 'River Crossing';
  @override
  String get tagline => 'Ferry everyone over, safely';
  @override
  String get rules =>
      'Tap travellers to seat them, then tap Cross.\nThe boat is small and needs someone who can row.\nNever leave the goat with the wolf or the cabbage unwatched.\nBandits must never outnumber monks on a bank or in the boat.\nA wife stays with no other husband unless hers is there.\nWin when everyone is on the far bank.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.sage;
  @override
  RiverEngine get engine => const RiverEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<RiverState, int> args) =>
      RiverBoard(args);

  /// A hint already seats the travellers, so the hand only presses Cross.
  @override
  List<Offset> handPath(RiverState s, int move, Size size) => [
    RiverLayout(size, s).goKey.center,
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(12, 36, 176, 56), seed: 5, radius: 6),
    const Color(0xFFBCD3DC),
  );
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(62, 62, 76, 26), seed: 83, radius: 13),
    const Color(0xFFC79A64),
  );
  for (final (at, colour) in const [
    (Offset(84, 60), Pz.indigo),
    (Offset(116, 60), Pz.brick),
    (Offset(40, 20), Pz.sage),
    (Offset(160, 108), Pz.plum),
  ]) {
    drawInked(canvas, inkCirclePath(at, 13, seed: 2), colour);
  }
}
