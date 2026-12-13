import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class TangoUi extends GameUi<TangoState, TangoMove> {
  const TangoUi();

  @override
  String get id => 'tango';
  @override
  String get title => 'Tango';
  @override
  String get tagline => 'Balance the suns and moons';
  @override
  String get rules =>
      'Fill every square with a sun or a moon.\nEach row and column has as many of one as the other.\nNo three of a kind side by side.\n= squares match, × squares differ.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.ochre;
  @override
  TangoEngine get engine => const TangoEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<TangoState, TangoMove> args,
  ) => TangoBoard(args);

  @override
  List<Offset> handPath(TangoState s, TangoMove move, Size size) => [
    GridGeom(size, s.n, s.n, margin: 10).center(move.cell),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(14, 10, 172, 100), seed: 17, radius: 14),
    const Color(0xFF3F5A8A),
    width: 3,
  );
  for (var i = 0; i < 12; i++) {
    final at = Offset(24 + (i * 53) % 150 + 0.0, 18 + (i * 31) % 84 + 0.0);
    canvas.drawCircle(at, 1.6, inkFill(const Color(0x99F3ECDD)));
  }
  drawSun(canvas, const Offset(66, 60), 100);
  drawMoon(canvas, const Offset(140, 58), 96);
}
