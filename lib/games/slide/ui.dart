import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class SlideUi extends GameUi<SlideState, int> {
  const SlideUi();

  @override
  String get id => 'slide';
  @override
  String get title => 'Sliding Tiles';
  @override
  String get tagline => 'Put the numbers back in order';
  @override
  String get rules =>
      'Tap a tile beside the gap to push it in.\nOrder the numbers row by row, gap last.\nGreen tiles are already home.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.teal;
  @override
  SlideEngine get engine => const SlideEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<SlideState, int> args) =>
      SlideBoard(args);

  @override
  List<Offset> handPath(SlideState s, int move, Size size) => [
    slideGeom(size, s).center(move),
  ];
}

void _art(Canvas canvas) {
  const tiles = [1, 2, 3, 4, 0, 5];
  for (var i = 0; i < 6; i++) {
    final r = Rect.fromLTWH(43.0 + (i % 3) * 39, 20.0 + (i ~/ 3) * 41, 36, 38);
    if (tiles[i] == 0) continue;
    drawInked(canvas, inkRectPath(r, seed: i, radius: 7), Pz.paper);
    drawText(canvas, '${tiles[i]}', r.center, 22);
  }
}
