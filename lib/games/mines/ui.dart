import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class MinesUi extends GameUi<MineState, MineMove> {
  const MinesUi();

  @override
  String get id => 'mines';
  @override
  String get title => 'Minesweeper';
  @override
  String get tagline => 'Read the meadow, never guess';
  @override
  String get rules =>
      'A number counts the mines in the squares around it.\nOpen every square that has no mine.\nUse Flag or a long press to mark a mine.\nNo board here ever needs a guess.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.sage;
  @override
  MineEngine get engine => const MineEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<MineState, MineMove> args,
  ) => MineBoard(args);

  @override
  List<Offset> handPath(MineState s, MineMove move, Size size) => [
    MineLayout(size, s).grid.center(move.cell),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(22, 8, 156, 104), seed: 31, radius: 14),
    const Color(0xFF93AE75),
    width: 3,
  );
  for (var i = 0; i < 14; i++) {
    final at = Offset(36 + (i * 47) % 130 + 0.0, 24 + (i * 29) % 74 + 0.0);
    drawInkLine(
      canvas,
      at,
      at + const Offset(3, -9),
      color: const Color(0xFF4F6B3D),
      seed: i,
    );
    drawInkLine(
      canvas,
      at + const Offset(6, 0),
      at + const Offset(8, -7),
      color: const Color(0xFF4F6B3D),
      seed: i + 5,
    );
  }
  for (final (x, y, n, col) in const [
    (44.0, 40.0, '1', Pz.indigo),
    (76.0, 40.0, '2', Pz.sage),
    (76.0, 72.0, '1', Pz.indigo),
  ]) {
    final r = Rect.fromCenter(center: Offset(x, y), width: 30, height: 30);
    drawInked(
      canvas,
      inkRectPath(r, seed: x.toInt(), radius: 4),
      const Color(0xFFEADDBE),
    );
    drawText(canvas, n, r.center, 24, color: col);
  }
  drawFlag(canvas, const Offset(122, 56), 62);
  drawMine(canvas, const Offset(154, 86), 34);
}
