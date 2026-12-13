import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class CodeBreakerUi extends GameUi<CodeState, List<int>> {
  const CodeBreakerUi();

  @override
  String get id => 'codebreaker';
  @override
  String get title => 'Code Breaker';
  @override
  String get tagline => 'Crack the hidden seals';
  @override
  String get rules =>
      'Guess the secret row of seals.\nA filled dot: one seal is right and in place.\nA ring: one seal is right but elsewhere.\nDots do not say which seal they mean.\nCrack it before the rows run out.';
  @override
  GameKind get kind => GameKind.moves;
  @override
  Color get accent => Pz.plum;
  @override
  CodeEngine get engine => const CodeEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<CodeState, List<int>> args,
  ) => CodeBoard(args);

  @override
  List<Offset> handPath(CodeState s, List<int> move, Size size) => [
    CodeLayout(size, s).checkKey.center,
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(24, 6, 152, 108), seed: 91, radius: 8),
    const Color(0xFFEFE2C2),
    width: 2.5,
  );
  const rows = [
    [0, 3, 1],
    [2, 0, 3],
  ];
  for (var y = 0; y < 2; y++) {
    for (var x = 0; x < 3; x++) {
      drawSeal(canvas, Offset(52.0 + x * 30, 30.0 + y * 34), 12, rows[y][x]);
    }
    canvas.drawCircle(Offset(146, 30.0 + y * 34), 5, inkFill(Pz.ink));
    canvas.drawCircle(Offset(162, 30.0 + y * 34), 5, inkStroke(2));
  }
  for (var x = 0; x < 3; x++) {
    final at = Offset(52.0 + x * 30, 98);
    drawInked(canvas, inkCirclePath(at, 11, seed: x), Pz.inkSoft);
    drawText(canvas, '?', at, 20, color: Pz.paper);
  }
}
