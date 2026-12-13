import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class ParkingUi extends GameUi<LotState, Slide> {
  const ParkingUi();

  @override
  String get id => 'parking';
  @override
  String get title => 'Parking Jam';
  @override
  String get tagline => 'Free the little red car';
  @override
  String get rules =>
      'Cars slide only forwards and backwards.\nThey cannot pass through each other or cones.\nOne slide of any length is one move.\nWin when the red car reaches the gate.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.brick;
  @override
  LotEngine get engine => const LotEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<LotState, Slide> args) =>
      LotBoard(args);

  @override
  List<Offset> handPath(LotState s, Slide move, Size size) {
    final g = lotGeom(size, s);
    final car = s.cars[move.car];
    final from = carRect(g, s, car).center;
    final shift = car.across
        ? Offset(move.by * g.cell, 0)
        : Offset(0, move.by * g.cell);
    return [from, from + shift];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(16, 6, 168, 108), seed: 22, radius: 12),
    const Color(0xFF5F5C57),
    width: 3,
  );
  for (var x = 46.0; x < 180; x += 34) {
    drawInkLine(
      canvas,
      Offset(x, 14),
      Offset(x, 40),
      color: const Color(0x77F3ECDD),
      seed: x.toInt(),
    );
  }
  drawCar(
    canvas,
    const Rect.fromLTWH(34, 46, 70, 34),
    Pz.brick,
    true,
    1,
    target: true,
  );
  drawCar(canvas, const Rect.fromLTWH(112, 24, 34, 80), Pz.sage, false, 2);
  drawCar(canvas, const Rect.fromLTWH(44, 80, 62, 30), Pz.ochre, true, 3);
  drawCar(canvas, const Rect.fromLTWH(148, 50, 30, 60), Pz.indigo, false, 4);
}
