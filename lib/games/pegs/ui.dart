import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class PegsUi extends GameUi<PegState, Jump> {
  const PegsUi();

  @override
  String get id => 'pegs';
  @override
  String get title => 'Peg Solitaire';
  @override
  String get tagline => 'Jump until one remains';
  @override
  String get rules =>
      'A peg jumps over a neighbour into an empty hole.\nThe jumped peg is taken away.\nWin with a single peg left.\nIf a hole is ringed, finish there.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.brick;
  @override
  PegEngine get engine => const PegEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<PegState, Jump> args) =>
      PegBoard(args);

  @override
  List<Offset> handPath(PegState s, Jump move, Size size) {
    final g = GridGeom(size, s.w, s.h, margin: 14);
    return [g.center(move.from), g.center(move.to)];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkCirclePath(const Offset(100, 60), 58, seed: 101, amp: 3),
    const Color(0xFFC9985F),
    width: 3,
  );
  for (var y = -1; y <= 1; y++) {
    for (var x = -2; x <= 2; x++) {
      final at = Offset(100 + x * 22.0, 60 + y * 26.0);
      if (x == 0 && y == 0) {
        drawInked(canvas, inkCirclePath(at, 6), const Color(0xFF7A5330));
      } else {
        drawPeg(canvas, at, 27, lifted: x == -2 && y == 0);
      }
    }
  }
}
