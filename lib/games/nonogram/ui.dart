import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class NonogramUi extends GameUi<NonoState, NonoMove> {
  const NonogramUi();

  @override
  String get id => 'nonogram';
  @override
  String get title => 'Nonogram';
  @override
  String get tagline => 'Numbers that draw a picture';
  @override
  String get rules =>
      'Numbers give the lengths of the inked blocks in each row and column, in order.\nBlocks are separated by at least one blank.\nA ? is a smudged number: a block of unknown length.\nCross out squares you know are blank.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.teal;
  @override
  NonoEngine get engine => const NonoEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<NonoState, NonoMove> args,
  ) => NonoBoard(args);

  @override
  List<Offset> handPath(NonoState s, NonoMove move, Size size) => [
    NonoLayout(size, s).grid.center(move.cell),
  ];
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(34, 6, 132, 108), seed: 3, radius: 4),
    const Color(0xFFFBF8EE),
  );
  const pic = ['.#.#.', '#####', '#####', '.###.', '..#..'];
  const clues = ['1 1', '5', '5', '3', '1'];
  for (var y = 0; y < 5; y++) {
    drawText(canvas, clues[y], Offset(56, 24 + y * 18), 17);
    for (var x = 0; x < 5; x++) {
      final r = Rect.fromLTWH(74 + x * 17, 16 + y * 18, 17, 18);
      if (pic[y][x] == '#')
        canvas.drawPath(
          inkRectPath(r.deflate(1.4), seed: x + y * 5, radius: 2),
          inkFill(y < 2 ? Pz.brick : Pz.teal),
        );
      canvas.drawRect(r, inkStroke(.7, const Color(0xFF5E7A8C)));
    }
  }
  drawInkLine(
    canvas,
    const Offset(146, 110),
    const Offset(178, 74),
    width: 8,
    color: Pz.ochre,
  );
  drawInkLine(canvas, const Offset(146, 110), const Offset(150, 106), width: 6);
}
