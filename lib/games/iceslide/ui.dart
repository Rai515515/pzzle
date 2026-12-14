import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class IceSlideUi extends GameUi<IceState, int> {
  const IceSlideUi();

  @override
  String get id => 'iceslide';
  @override
  String get title => 'Ice Slide';
  @override
  String get tagline => 'Nothing stops on ice, nearly';
  @override
  String get rules =>
      'Swipe or press an arrow. The puck slides until something stops it.\nStop it on the matching square.\nCollect every star on the way. Sand stops you.\nWith two pucks, tap the one you want to push.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.plum;
  @override
  IceEngine get engine => const IceEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<IceState, int> args) =>
      IceBoard(args);

  @override
  List<Offset> handPath(IceState s, int move, Size size) => [
    IceLayout(size, s).keys[move % 4].center,
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(20, 14, 160, 92), seed: 91, radius: 14),
    const Color(0xFFD5E7EC),
    width: 3,
  );
  canvas.drawRect(const Rect.fromLTWH(140, 30, 26, 26), inkStroke(4, Pz.brick));
  for (var x = 66.0; x < 130; x += 16) {
    drawInkLine(canvas, Offset(x, 80), Offset(x + 8, 80), width: 2.2);
  }
  drawInked(canvas, inkCirclePath(const Offset(46, 80), 15, seed: 3), Pz.brick);
  drawInked(
    canvas,
    inkCirclePath(const Offset(154, 80), 15, seed: 8),
    const Color(0xFF8C867D),
  );
}
