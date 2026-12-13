import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class SokobanUi extends GameUi<SokoState, int> {
  const SokobanUi();

  @override
  String get id => 'sokoban';
  @override
  String get title => 'Sokoban';
  @override
  String get tagline => 'Put every crate on its mark';
  @override
  String get rules =>
      'Swipe, tap or use the keys to walk.\nWalk into a crate to push it. Crates cannot be pulled.\nWin when every crate sits on a mark.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.brick;
  @override
  SokoEngine get engine => const SokoEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<SokoState, int> args) =>
      SokoBoard(args);

  @override
  List<Offset> handPath(SokoState s, int move, Size size) => [
    SokoLayout(size, s).keys[move].center,
  ];
}

void _art(Canvas canvas) {
  drawInkLine(canvas, const Offset(10, 104), const Offset(190, 104), width: 3);
  for (final (x, y, fill) in const [
    (96.0, 62.0, Color(0xFFC9985F)),
    (138.0, 62.0, Color(0xFFC9985F)),
    (117.0, 21.0, Pz.sage),
  ]) {
    final r = Rect.fromLTWH(x, y, 40, 40);
    drawInked(
      canvas,
      inkRectPath(r, seed: x.toInt(), radius: 3),
      fill,
      width: 2.4,
    );
    drawInkLine(
      canvas,
      r.bottomLeft + const Offset(6, -6),
      r.topRight + const Offset(-6, 6),
      seed: 2,
    );
  }
  // Keeper leaning into the stack.
  drawInked(
    canvas,
    inkPolyPath(const [
      Offset(62, 62),
      Offset(80, 60),
      Offset(66, 88),
      Offset(48, 84),
    ], seed: 4),
    Pz.indigo,
  );
  drawInkLine(canvas, const Offset(52, 84), const Offset(40, 104), width: 6);
  drawInkLine(
    canvas,
    const Offset(62, 86),
    const Offset(66, 104),
    width: 6,
    seed: 3,
  );
  drawInkLine(
    canvas,
    const Offset(72, 66),
    const Offset(95, 70),
    width: 5,
    seed: 5,
  );
  drawInked(
    canvas,
    inkCirclePath(const Offset(78, 47), 12, seed: 7),
    const Color(0xFFF1CBA5),
  );
  drawInked(
    canvas,
    inkPolyPath(const [
      Offset(64, 43),
      Offset(72, 32),
      Offset(87, 33),
      Offset(93, 42),
    ], seed: 8),
    Pz.brick,
  );
}
