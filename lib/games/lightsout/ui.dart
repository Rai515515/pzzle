import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class LightsOutUi extends GameUi<LampState, int> {
  const LightsOutUi();

  @override
  String get id => 'lightsout';
  @override
  String get title => 'Lights Out';
  @override
  String get tagline => 'Put every lamp to sleep';
  @override
  String get rules =>
      'Pressing a lamp flips it and its neighbours.\nStones glow and go dark but cannot be pressed.\nSome floors flip diagonals, or wrap around the edges.\nWin when every lamp is dark.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.indigo;
  @override
  LampEngine get engine => const LampEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<LampState, int> args) =>
      LampBoard(args);

  @override
  List<Offset> handPath(LampState s, int move, Size size) => [
    GridGeom(size, s.w, s.h, margin: 16).center(move),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(18, 8, 164, 104), seed: 14, radius: 12),
    const Color(0xFF39434F),
    width: 3,
  );
  for (var i = 0; i < 8; i++) {
    final at = Offset(48.0 + (i % 4) * 35, 36.0 + (i ~/ 4) * 46);
    final on = const {0, 2, 5, 7}.contains(i);
    drawInkLine(
      canvas,
      Offset(at.dx, at.dy - 28),
      at - const Offset(0, 12),
      width: 2,
      color: Pz.paper,
      seed: i,
    );
    if (on) canvas.drawCircle(at, 19, inkFill(const Color(0x55F2C14E)));
    drawInked(
      canvas,
      inkCirclePath(at, 12, seed: i),
      on ? const Color(0xFFF7D77A) : const Color(0xFF6B7482),
    );
    drawInked(
      canvas,
      inkRectPath(
        Rect.fromLTWH(at.dx - 5, at.dy - 17, 10, 7),
        seed: i,
        radius: 1,
      ),
      Pz.inkSoft,
    );
  }
}
