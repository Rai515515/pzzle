import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class HanoiUi extends GameUi<TowerState, TowerMove> {
  const HanoiUi();

  @override
  String get id => 'hanoi';
  @override
  String get title => 'Tower of Hanoi';
  @override
  String get tagline => 'Move the tower to the star';
  @override
  String get rules =>
      'Tap a peg to lift its top disc, then tap where it goes.\nA disc never rests on a smaller one.\nStack every disc on the starred peg.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.ochre;
  @override
  TowerEngine get engine => const TowerEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<TowerState, TowerMove> args,
  ) => TowerBoard(args);

  @override
  List<Offset> handPath(TowerState s, TowerMove move, Size size) {
    final l = TowerLayout(size, s);
    return [l.center(move.from), l.center(move.to)];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(14, 96, 172, 12), seed: 71, radius: 4),
    const Color(0xFFC79A64),
  );
  for (var i = 0; i < 3; i++) {
    drawInked(
      canvas,
      inkRectPath(Rect.fromLTWH(46.0 + i * 52, 24, 8, 72), seed: i, radius: 3),
      const Color(0xFFC79A64),
    );
  }
  const inks = [Pz.brick, Pz.sage, Pz.indigo];
  for (var i = 0; i < 3; i++) {
    final w = 46.0 - i * 11;
    drawInked(
      canvas,
      inkRectPath(
        Rect.fromLTWH(50 - w / 2, 80.0 - i * 17, w, 15),
        seed: i,
        radius: 6,
      ),
      inks[i],
    );
  }
}
