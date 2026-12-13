import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class UntangleUi extends GameUi<KnotState, DotMove> {
  const UntangleUi();

  @override
  String get id => 'untangle';
  @override
  String get title => 'Untangle';
  @override
  String get tagline => 'Pull the strings apart';
  @override
  String get rules =>
      'Move dots into empty peg holes.\nWin when no strings cross.\nA string may not run through another dot.\nCrossed dots with an X are pinned.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.sage;
  @override
  KnotEngine get engine => const KnotEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<KnotState, DotMove> args) =>
      KnotBoard(args);

  @override
  List<Offset> handPath(KnotState s, DotMove move, Size size) {
    final l = KnotLayout(size, s);
    return [l.holes[s.at[move.dot]], l.holes[move.hole]];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(14, 8, 172, 104), seed: 111, radius: 14),
    const Color(0xFFD9BF8F),
    width: 3,
  );
  const p = [
    Offset(46, 28),
    Offset(150, 34),
    Offset(60, 94),
    Offset(140, 90),
    Offset(102, 58),
  ];
  const e = [(0, 3), (1, 2), (0, 1), (2, 3), (4, 0), (4, 1)];
  for (var i = 0; i < e.length; i++) {
    drawInkLine(
      canvas,
      p[e[i].$1],
      p[e[i].$2],
      width: 3.5,
      color: i < 2 ? Pz.brick : Pz.sage,
      seed: i,
    );
  }
  for (var n = 0; n < p.length; n++) {
    drawInked(canvas, inkCirclePath(p[n], 10, seed: n), Pz.ochre, width: 2.5);
  }
}
