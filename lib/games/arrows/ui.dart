import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class ArrowsUi extends GameUi<ArrowState, int> {
  const ArrowsUi();

  @override
  String get id => 'arrows';
  @override
  String get title => 'Arrow Escape';
  @override
  String get tagline => 'Let every arrow fly';
  @override
  String get rules =>
      'Tap an arrow to send it straight off the page.\nIf something is in the way you lose a heart.\nSlanted plates turn a flight; ringed ones swing after use.\nWin when the page is empty.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.teal;
  @override
  ArrowEngine get engine => const ArrowEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<ArrowState, int> args) =>
      ArrowBoard(args);

  @override
  List<Offset> handPath(ArrowState s, int move, Size size) => [
    arrowGeom(size, s).center(s.arrows[move].cells.last),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(20, 8, 160, 104), seed: 27, radius: 8),
    const Color(0xFFFBF8EE),
    width: 2.5,
  );
  drawArrow(
    canvas,
    const [Offset(40, 90), Offset(40, 44), Offset(76, 44)],
    1,
    34,
    Pz.indigo,
  );
  drawArrow(canvas, const [Offset(110, 98), Offset(110, 46)], 0, 34, Pz.brick);
  drawArrow(canvas, const [Offset(160, 80), Offset(134, 80)], 3, 34, Pz.teal);
  drawArrow(canvas, const [Offset(72, 80)], 2, 34, Pz.plum);
}
