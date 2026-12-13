import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class LaserUi extends GameUi<LaserState, LaserMove> {
  const LaserUi();

  @override
  String get id => 'laser';
  @override
  String get title => 'Laser Mirrors';
  @override
  String get tagline => 'Bend the light to every star';
  @override
  String get rules =>
      'Place mirrors so the beam passes through every star.\nTap a square to cycle through your pieces.\nA double-line mirror reflects and lets light through.\nStone blocks the beam.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.indigo;
  @override
  LaserEngine get engine => const LaserEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<LaserState, LaserMove> args,
  ) => LaserBoard(args);

  @override
  List<Offset> handPath(LaserState s, LaserMove move, Size size) => [
    laserGeom(size, s).center(move.cell),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(14, 8, 172, 104), seed: 131, radius: 10),
    const Color(0xFF2F3A55),
    width: 3,
  );
  const path = [
    Offset(32, 90),
    Offset(84, 90),
    Offset(84, 34),
    Offset(166, 34),
  ];
  for (var i = 0; i < 3; i++) {
    canvas.drawLine(
      path[i],
      path[i + 1],
      inkStroke(8, const Color(0x55FF8A6B)),
    );
    canvas.drawLine(
      path[i],
      path[i + 1],
      inkStroke(3, const Color(0xFFFF8A6B)),
    );
  }
  drawInked(canvas, inkCirclePath(const Offset(32, 90), 12, seed: 3), Pz.ochre);
  drawMirror(canvas, const Offset(84, 90), 34, 1);
  drawMirror(canvas, const Offset(84, 34), 34, 1);
  drawStar(canvas, const Offset(130, 34), 14, true);
  drawStar(canvas, const Offset(130, 86), 14, false);
}
