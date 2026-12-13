import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class KakuroUi extends GameUi<KakuroState, KakuroMove> {
  const KakuroUi();

  @override
  String get id => 'kakuro';
  @override
  String get title => 'Kakuro';
  @override
  String get tagline => 'Crosswords made of sums';
  @override
  String get rules =>
      'Fill white squares with 1 to 9.\nThe top number is the sum of the run to its right.\nThe bottom number is the sum of the run below.\nNo digit repeats inside a run.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => const Color(0xFF8E6A45);
  @override
  KakuroEngine get engine => const KakuroEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<KakuroState, KakuroMove> args,
  ) => KakuroBoard(args);

  @override
  List<Offset> handPath(KakuroState s, KakuroMove move, Size size) => [
    KakuroLayout(size, s).keys[move.digit == 0 ? 9 : move.digit - 1].center,
  ];
}

void _art(Canvas canvas) {
  for (var y = 0; y < 3; y++) {
    for (var x = 0; x < 4; x++) {
      final r = Rect.fromLTWH(32 + x * 34, 9 + y * 34, 34, 34);
      final dark = x == 0 || y == 0;
      canvas.drawRect(
        r,
        inkFill(dark ? const Color(0xFF4A3A2E) : const Color(0xFFFBF6E9)),
      );
      canvas.drawRect(r, inkStroke(1.6));
      if (dark && (x > 0) != (y > 0)) {
        drawInkLine(
          canvas,
          r.topLeft,
          r.bottomRight,
          width: 1.4,
          color: Pz.paper,
        );
        drawText(
          canvas,
          x == 0 ? (y == 1 ? '8' : '12') : ['11', '4', '9'][x - 1],
          r.topLeft + Offset(x == 0 ? 24 : 10, x == 0 ? 10 : 24),
          14,
          color: Pz.paper,
        );
      }
    }
  }
  for (final (at, d) in const [
    (Offset(83, 60), '5'),
    (Offset(117, 60), '1'),
    (Offset(151, 60), '2'),
    (Offset(83, 94), '6'),
    (Offset(117, 94), '3'),
  ]) {
    drawText(canvas, d, at, 26, color: Pz.indigo);
  }
}
