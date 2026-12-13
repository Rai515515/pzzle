import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class PipesUi extends GameUi<PipeState, int> {
  const PipesUi();

  @override
  String get id => 'pipes';
  @override
  String get title => 'Pipe Connect';
  @override
  String get tagline => 'Let the water reach everything';
  @override
  String get rules =>
      'Tap a pipe to turn it a quarter.\nWater flows from the square tank.\nWin when every pipe is filled and no end is open.\nOn dotted boards pipes wrap around the edges.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.teal;
  @override
  PipeEngine get engine => const PipeEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<PipeState, int> args) =>
      PipeBoard(args);

  @override
  List<Offset> handPath(PipeState s, int move, Size size) => [
    GridGeom(size, s.w, s.h, margin: 14).center(move),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(14, 8, 172, 104), seed: 81, radius: 10),
    const Color(0xFFE7ECF3),
    width: 3,
  );
  const masks = [6, 10, 10, 12, 1, 6, 8, 5];
  for (var i = 0; i < 8; i++) {
    drawPipe(
      canvas,
      Offset(46.0 + (i % 4) * 36, 42.0 + (i ~/ 4) * 36),
      36,
      masks[i],
      i < 6,
    );
  }
  drawInked(
    canvas,
    inkRectPath(
      Rect.fromCircle(center: const Offset(46, 42), radius: 10),
      seed: 3,
    ),
    Pz.ochre,
  );
}
