import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class WaterSortUi extends GameUi<WaterState, Pour> {
  const WaterSortUi();

  @override
  String get id => 'watersort';
  @override
  String get title => 'Water Sort';
  @override
  String get tagline => 'One colour to each glass';
  @override
  String get rules =>
      'Tap a tube, then another, to pour its top colour.\nYou can pour only onto the same colour or into an empty tube.\nWin when every tube is empty or full of one colour.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.indigo;
  @override
  WaterEngine get engine => const WaterEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<WaterState, Pour> args) =>
      WaterBoard(args);

  @override
  List<Offset> handPath(WaterState s, Pour move, Size size) {
    final layout = TubeLayout(size, s.tubes.length);
    return [layout.tube(move.from).center, layout.tube(move.to).center];
  }
}

void _art(Canvas canvas) {
  drawInkLine(
    canvas,
    const Offset(14, 108),
    const Offset(186, 108),
    width: 5,
    color: const Color(0xFF6B5847),
  );
  const fills = [
    [Pz.brick, Pz.ochre, Pz.brick],
    [Pz.indigo, Pz.indigo, Pz.indigo, Pz.indigo],
    [Pz.sage, Pz.plum],
  ];
  for (var i = 0; i < 3; i++) {
    final x = 38.0 + i * 52;
    final body = RRect.fromRectAndCorners(
      Rect.fromLTWH(x, 22, 30, 84),
      bottomLeft: const Radius.circular(15),
      bottomRight: const Radius.circular(15),
    );
    canvas.save();
    canvas.clipRRect(body);
    for (var k = 0; k < fills[i].length; k++) {
      final band = Rect.fromLTWH(x, 106 - (k + 1) * 19, 30, 20);
      canvas.drawRect(band, inkFill(fills[i][k]));
      drawInkLine(canvas, band.topLeft, band.topRight, width: 1.4, seed: i + k);
    }
    canvas.restore();
    canvas.drawRRect(body, inkStroke(2.4));
    drawInkLine(
      canvas,
      Offset(x - 4, 22),
      Offset(x + 34, 22),
      width: 3,
      seed: i,
    );
  }
  drawLiquidMark(canvas, 0, const Offset(53, 96), 5);
  drawLiquidMark(canvas, 3, const Offset(105, 96), 5);
}
