import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class QueensUi extends GameUi<QueenState, QueenMove> {
  const QueensUi();

  @override
  String get id => 'queens';
  @override
  String get title => 'Queens';
  @override
  String get tagline => 'Crowns that never touch';
  @override
  String get rules =>
      'Place one crown in every row, column and coloured region (two on twin boards).\nCrowns may not touch, not even diagonally.\nTap once for a cross, twice for a crown.\nInk blots can never hold a crown.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.plum;
  @override
  QueenEngine get engine => const QueenEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<QueenState, QueenMove> args,
  ) => QueenBoard(args);

  @override
  List<Offset> handPath(QueenState s, QueenMove move, Size size) => [
    GridGeom(size, s.n, s.n, margin: 10).center(move.cell),
  ];
}

void _art(Canvas canvas) {
  const tints = [
    Color(0xFFE7B7A8),
    Color(0xFFF0D594),
    Color(0xFFA9CCC8),
    Color(0xFFD3B4CB),
  ];
  const map = ['AABB', 'ACCB', 'DCCB', 'DDDB'];
  for (var y = 0; y < 4; y++) {
    for (var x = 0; x < 4; x++) {
      final r = Rect.fromLTWH(48 + x * 26, 8 + y * 26, 26, 26);
      canvas.drawRect(r, inkFill(tints[map[y].codeUnitAt(x) - 65]));
      canvas.drawRect(r, inkStroke(1));
    }
  }
  canvas.drawPath(
    inkRectPath(const Rect.fromLTWH(48, 8, 104, 104), seed: 2, radius: 3),
    inkStroke(3.5),
  );
  for (final at in const [
    Offset(87, 21),
    Offset(139, 47),
    Offset(61, 73),
    Offset(113, 99),
  ]) {
    drawCrown(canvas, at, 30, Pz.ochre);
  }
}
