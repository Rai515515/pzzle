import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Board above, digit keys below; shared by painting, taps and the tutorial.
class SudokuLayout {
  SudokuLayout(Size size, this.n) : perRow = n > 6 ? 5 : n + 1, keyH = 50 {
    final rows = ((n + 1) / perRow).ceil();
    padTop = size.height - rows * (keyH + 6);
    grid = GridGeom(size, n, n, bottom: rows * (keyH + 6) + 4);
    keyW = (size.width - 12) / perRow;
  }
  final int n;
  final int perRow;
  final double keyH;
  late final double padTop;
  late final double keyW;
  late final GridGeom grid;

  /// Keys 0..n-1 are digits, key n erases.
  Rect key(int i) => Rect.fromLTWH(
    6 + (i % perRow) * keyW + 3,
    padTop + (i ~/ perRow) * (keyH + 6),
    keyW - 6,
    keyH,
  );
}

class SudokuBoard extends StatefulWidget {
  const SudokuBoard(this.args, {super.key});
  final BoardArgs<SudokuState, SudokuMove> args;

  @override
  State<SudokuBoard> createState() => _SudokuBoardState();
}

class _SudokuBoardState extends State<SudokuBoard> {
  int? _selected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final layout = SudokuLayout(box.biggest, s.size);
      final selected = widget.args.highlight?.cell ?? _selected;
      return Touch(
        label: 'Sudoku grid',
        onTap: (p) {
          final cell = layout.grid.indexAt(p);
          if (cell != null) {
            setState(() => _selected = cell);
            return;
          }
          for (var i = 0; i <= s.size; i++) {
            if (layout.key(i).contains(p) && selected != null) {
              widget.args.play((
                cell: selected,
                digit: i == s.size ? 0 : i + 1,
              ));
              return;
            }
          }
        },
        painter: Draw((canvas, size) => _paint(canvas, layout, s, selected)),
      );
    },
  );

  void _paint(
    Canvas canvas,
    SudokuLayout layout,
    SudokuState s,
    int? selected,
  ) {
    final g = layout.grid;
    final conflicts = s.conflicts;
    // Wooden tray with grain.
    final tray = g.bounds.inflate(6);
    drawInked(
      canvas,
      inkRectPath(tray, seed: 8, radius: 12),
      const Color(0xFFC9985F),
      width: 2.5,
    );
    for (var i = 0; i < 7; i++) {
      final y = tray.top + tray.height * (i + .5) / 7;
      drawInkLine(
        canvas,
        Offset(tray.left + 2, y),
        Offset(tray.right - 2, y + 3),
        width: 1,
        color: const Color(0x55704A24),
        seed: i,
      );
    }
    for (var i = 0; i < s.values.length; i++) {
      final r = g.rect(i);
      var fill = s.given[i] ? const Color(0xFFEADFC4) : const Color(0xFFFBF6E9);
      if (s.diagonals &&
          (i % s.size == i ~/ s.size ||
              i % s.size + i ~/ s.size == s.size - 1)) {
        fill = Color.lerp(fill, Pz.ochre, .28)!;
      }
      if (i == selected) fill = Color.lerp(fill, Pz.teal, .35)!;
      canvas.drawRect(r.deflate(.5), inkFill(fill));
      if (conflicts.contains(i))
        drawHatch(canvas, r.deflate(1), gap: 6, color: const Color(0x99B5523B));
      final v = s.values[i];
      if (v != 0) {
        final colour = conflicts.contains(i)
            ? Pz.brick
            : (s.given[i] ? Pz.ink : Pz.indigo);
        drawText(canvas, '$v', r.center, g.cell * .7, color: colour);
      }
    }
    for (var i = 0; i <= s.size; i++) {
      final x = g.origin.dx + g.cell * i;
      final y = g.origin.dy + g.cell * i;
      drawInkLine(
        canvas,
        Offset(x, g.bounds.top),
        Offset(x, g.bounds.bottom),
        width: i % s.boxW == 0 ? 2.8 : .8,
        seed: i + 2,
      );
      drawInkLine(
        canvas,
        Offset(g.bounds.left, y),
        Offset(g.bounds.right, y),
        width: i % s.boxH == 0 ? 2.8 : .8,
        seed: i + 30,
      );
    }
    if (selected != null) {
      canvas.drawPath(
        inkRectPath(g.rect(selected).deflate(1.5), seed: 5),
        inkStroke(2.6, Pz.teal),
      );
    }
    final hl = widget.args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl.cell));
    for (var i = 0; i <= s.size; i++) {
      final r = layout.key(i);
      final used =
          i < s.size && s.values.where((v) => v == i + 1).length >= s.size;
      drawInked(
        canvas,
        inkRectPath(r, seed: i + 60),
        used ? Pz.paperDeep : const Color(0xFFFBF6E9),
      );
      drawText(
        canvas,
        i == s.size ? 'erase' : '${i + 1}',
        r.center,
        i == s.size ? 18 : 28,
        color: used ? Pz.inkSoft : Pz.ink,
      );
      if (hl != null && i == (hl.digit == 0 ? s.size : hl.digit - 1))
        drawHighlight(canvas, r);
    }
  }
}
