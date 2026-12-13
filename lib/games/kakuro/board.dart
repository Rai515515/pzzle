import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Grid above two rows of digit keys.
class KakuroLayout {
  KakuroLayout(Size size, KakuroState s)
    : grid = GridGeom(size, s.w, s.h, margin: 8, bottom: 116) {
    final keyW = (size.width - 12) / 5;
    keys = [
      for (var i = 0; i < 10; i++)
        Rect.fromLTWH(
          9 + (i % 5) * keyW,
          size.height - 112 + (i ~/ 5) * 56,
          keyW - 6,
          50,
        ),
    ];
  }
  final GridGeom grid;

  /// Keys 0..8 are digits 1..9, key 9 erases.
  late final List<Rect> keys;
}

class KakuroBoard extends StatefulWidget {
  const KakuroBoard(this.args, {super.key});
  final BoardArgs<KakuroState, KakuroMove> args;

  @override
  State<KakuroBoard> createState() => _KakuroBoardState();
}

class _KakuroBoardState extends State<KakuroBoard> {
  int? _selected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = KakuroLayout(box.biggest, s);
      final selected = widget.args.highlight?.cell ?? _selected;
      return Touch(
        label: 'Kakuro grid',
        onTap: (p) {
          final cell = l.grid.indexAt(p);
          if (cell != null) {
            if (s.white[cell]) setState(() => _selected = cell);
            return;
          }
          for (var i = 0; i < 10; i++) {
            if (selected != null && l.keys[i].contains(p)) {
              widget.args.play((cell: selected, digit: i == 9 ? 0 : i + 1));
            }
          }
        },
        painter: Draw((canvas, size) => _paint(canvas, l, s, selected)),
      );
    },
  );

  void _paint(Canvas canvas, KakuroLayout l, KakuroState s, int? selected) {
    final g = l.grid;
    final c = g.cell;
    final bad = s.conflicts;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(6), seed: 61, radius: 8),
      const Color(0xFF6B4F3A),
      width: 3,
    );
    for (var i = 0; i < s.values.length; i++) {
      final r = g.rect(i);
      if (s.white[i]) {
        canvas.drawRect(
          r.deflate(1),
          inkFill(
            i == selected ? const Color(0xFFCBE0DC) : const Color(0xFFFBF6E9),
          ),
        );
        if (bad.contains(i))
          drawHatch(
            canvas,
            r.deflate(2),
            color: const Color(0x99B5523B),
            width: 2,
          );
        if (s.values[i] != 0)
          drawText(
            canvas,
            '${s.values[i]}',
            r.center,
            c * .66,
            color: bad.contains(i) ? Pz.brick : Pz.indigo,
          );
      } else {
        canvas.drawRect(r.deflate(1), inkFill(const Color(0xFF4A3A2E)));
        final clue = s.clues[i];
        if (clue != null) {
          drawInkLine(
            canvas,
            r.topLeft,
            r.bottomRight,
            width: 1.4,
            color: Pz.paper,
            seed: i,
          );
          if (clue.$1 > 0)
            drawText(
              canvas,
              '${clue.$1}',
              r.topLeft + Offset(c * .28, c * .71),
              c * .36,
              color: Pz.paper,
            );
          if (clue.$2 > 0)
            drawText(
              canvas,
              '${clue.$2}',
              r.topLeft + Offset(c * .71, c * .28),
              c * .36,
              color: Pz.paper,
            );
        }
      }
      canvas.drawRect(r, inkStroke(1.2));
    }
    final hl = widget.args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl.cell));
    for (var i = 0; i < 10; i++) {
      final r = l.keys[i];
      drawInked(canvas, inkRectPath(r, seed: i + 60), const Color(0xFFFBF6E9));
      drawText(
        canvas,
        i == 9 ? 'erase' : '${i + 1}',
        r.center,
        i == 9 ? 18 : 28,
      );
      if (hl != null && i == (hl.digit == 0 ? 9 : hl.digit - 1))
        drawHighlight(canvas, r);
    }
  }
}
