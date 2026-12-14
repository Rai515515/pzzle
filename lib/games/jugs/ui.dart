import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class JugsUi extends GameUi<JugState, PourMove> {
  const JugsUi();

  @override
  String get id => 'jugs';
  @override
  String get title => 'Water Jugs';
  @override
  String get tagline => 'Measure without any marks';
  @override
  String get rules =>
      'Tap where to pour from, then where to pour to.\nPouring stops when one jug is empty or the other full.\nWin when any jug holds exactly the target.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.indigo;
  @override
  JugEngine get engine => const JugEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<JugState, PourMove> args) =>
      JugBoard(args);

  @override
  List<Offset> handPath(JugState s, PourMove move, Size size) {
    final l = JugLayout(size, s);
    return [l.source(move.from), l.target(move.to)];
  }
}

void _art(Canvas canvas) {
  const jugs = [
    (Rect.fromLTWH(30, 18, 44, 90), .6),
    (Rect.fromLTWH(88, 46, 38, 62), .3),
    (Rect.fromLTWH(140, 66, 32, 42), .8),
  ];
  for (var i = 0; i < jugs.length; i++) {
    final (r, level) = jugs[i];
    drawInked(canvas, inkRectPath(r, seed: i, radius: 8), Pz.paper);
    drawInked(
      canvas,
      inkRectPath(
        Rect.fromLTRB(
          r.left + 4,
          r.bottom - r.height * level,
          r.right - 4,
          r.bottom - 3,
        ),
        seed: i + 7,
        radius: 5,
      ),
      const Color(0xFF8FB7C9),
    );
  }
}
