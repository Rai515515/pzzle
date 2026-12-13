import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class FlowUi extends GameUi<FlowState, FlowMove> {
  const FlowUi();

  @override
  String get id => 'flow';
  @override
  String get title => 'Flow';
  @override
  String get tagline => 'Join every pair, fill every square';
  @override
  String get rules =>
      'Drag from a number to its twin.\nPaths cannot cross; a new path cuts an old one.\nWin when all pairs are joined and every open square is used.\nTap a number to clear its path.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.plum;
  @override
  FlowEngine get engine => const FlowEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<FlowState, FlowMove> args,
  ) => FlowBoard(args);

  @override
  List<Offset> handPath(FlowState s, FlowMove move, Size size) {
    final g = GridGeom(size, s.w, s.h, margin: 12);
    final cells = move.cells.isEmpty
        ? [s.pairs[move.colour].first]
        : move.cells;
    return [for (final c in cells) g.center(c)];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(20, 10, 160, 100), seed: 4, radius: 10),
    const Color(0xFFE8D3AC),
    width: 3,
  );
  void string(List<Offset> p, Color color, String n) {
    final path = Path()
      ..moveTo(p[0].dx, p[0].dy)
      ..cubicTo(p[1].dx, p[1].dy, p[2].dx, p[2].dy, p[3].dx, p[3].dy);
    canvas.drawPath(path, inkStroke(11, Pz.ink));
    canvas.drawPath(path, inkStroke(7, color));
    for (final at in [p[0], p[3]]) {
      drawInked(canvas, inkCirclePath(at, 11, seed: at.dx.toInt()), color);
      drawText(canvas, n, at, 16, color: Pz.paper);
    }
  }

  string(
    const [Offset(42, 30), Offset(110, -4), Offset(90, 80), Offset(158, 38)],
    Pz.brick,
    '1',
  );
  string(
    const [Offset(44, 90), Offset(60, 30), Offset(110, 120), Offset(122, 74)],
    Pz.indigo,
    '2',
  );
  string(
    const [Offset(74, 60), Offset(100, 40), Offset(150, 110), Offset(160, 86)],
    Pz.sage,
    '3',
  );
}
