import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class LightUpUi extends GameUi<AkariState, AkariMove> {
  const LightUpUi();

  @override
  String get id => 'lightup';
  @override
  String get title => 'Light Up';
  @override
  String get tagline => 'No dark corners left';
  @override
  String get rules =>
      'Place bulbs so every square is lit.\nA bulb lights along its row and column until a post.\nTwo bulbs may not shine on each other.\nA numbered post has that many bulbs beside it.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.ochre;
  @override
  AkariEngine get engine => const AkariEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<AkariState, AkariMove> args,
  ) => AkariBoard(args);

  @override
  List<Offset> handPath(AkariState s, AkariMove move, Size size) => [
    GridGeom(size, s.w, s.h, margin: 10).center(move.cell),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(14, 8, 172, 104), seed: 71, radius: 10),
    const Color(0xFF39434F),
    width: 3,
  );
  canvas.drawPath(
    inkPolyPath(const [
      Offset(72, 40),
      Offset(20, 106),
      Offset(130, 106),
    ], seed: 2),
    inkFill(const Color(0x66F9E7AE)),
  );
  canvas.drawRect(
    const Rect.fromLTWH(20, 38, 160, 24),
    inkFill(const Color(0x44F9E7AE)),
  );
  drawBulb(canvas, const Offset(72, 50), 74);
  final post = const Rect.fromLTWH(128, 60, 40, 40);
  drawInked(
    canvas,
    inkRectPath(post, seed: 4, radius: 4),
    const Color(0xFF4A3F38),
  );
  drawText(canvas, '1', post.center, 28, color: Pz.paper);
}
