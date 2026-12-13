import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class SudokuUi extends GameUi<SudokuState, SudokuMove> {
  const SudokuUi();

  @override
  String get id => 'sudoku';
  @override
  String get title => 'Sudoku';
  @override
  String get tagline => 'Every digit in its place';
  @override
  String get rules =>
      'Every row, column and box holds each digit exactly once.\nTap a cell, then a digit.\nOn crossed boards both diagonals follow the rule too.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.ochre;
  @override
  SudokuEngine get engine => const SudokuEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<SudokuState, SudokuMove> args,
  ) => SudokuBoard(args);

  @override
  List<Offset> handPath(SudokuState s, SudokuMove move, Size size) {
    final layout = SudokuLayout(size, s.size);
    return [layout.key(move.digit == 0 ? s.size : move.digit - 1).center];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(40, 8, 104, 104), seed: 2, radius: 10),
    const Color(0xFFC9985F),
    width: 2.5,
  );
  const digits = {0: '5', 2: '9', 4: '1', 5: '7', 7: '3'};
  for (var i = 0; i < 9; i++) {
    final r = Rect.fromLTWH(47 + (i % 3) * 31, 15 + (i ~/ 3) * 31, 28, 28);
    drawInked(
      canvas,
      inkRectPath(r, seed: i + 4, radius: 4),
      i == 4 ? Pz.ochre : const Color(0xFFFBF6E9),
      width: 1.6,
    );
    if (digits[i] != null) drawText(canvas, digits[i]!, r.center, 24);
  }
  // A well-used pencil.
  canvas.save();
  canvas.translate(160, 100);
  canvas.rotate(-1.05);
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(0, -6, 66, 12), seed: 9, radius: 2),
    Pz.brick,
  );
  drawInked(
    canvas,
    inkPolyPath(const [Offset(66, -6), Offset(84, 0), Offset(66, 6)], seed: 3),
    const Color(0xFFE9C79B),
  );
  canvas.drawPath(
    inkPolyPath(const [Offset(78, -2), Offset(85, 0), Offset(78, 2)], amp: .3),
    inkFill(Pz.ink),
  );
  canvas.restore();
}
