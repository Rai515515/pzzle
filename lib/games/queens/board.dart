import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const _tints = [
  Color(0xFFE7B7A8),
  Color(0xFFF0D594),
  Color(0xFFBFCFAE),
  Color(0xFFA9CCC8),
  Color(0xFFB7C3DD),
  Color(0xFFD3B4CB),
  Color(0xFFD8C3A5),
  Color(0xFFC9C6BE),
  Color(0xFFF3C9A0),
];

void drawCrown(Canvas canvas, Offset at, double s, Color fill) {
  Offset p(double x, double y) => at + Offset(x * s, y * s);
  drawInked(
    canvas,
    inkPolyPath(
      [
        p(-.32, .22),
        p(-.36, -.22),
        p(-.16, -.02),
        p(0, -.32),
        p(.16, -.02),
        p(.36, -.22),
        p(.32, .22),
      ],
      seed: 9,
      amp: s * .015,
    ),
    fill,
    width: s * .06,
  );
  drawInkLine(canvas, p(-.26, .13), p(.26, .13), width: s * .04);
}

class QueenBoard extends StatelessWidget {
  const QueenBoard(this.args, {super.key});
  final BoardArgs<QueenState, QueenMove> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = GridGeom(box.biggest, s.n, s.n, margin: 10);
      return Touch(
        label: 'Crown board ${s.n} by ${s.n}. Tap: cross, again: crown.',
        onTap: (p) {
          final cell = g.indexAt(p);
          if (cell == null) return;
          final hl = args.highlight;
          final next = hl != null && hl.cell == cell
              ? hl.value
              : const [2, 0, 1][s.cells[cell]];
          args.play((cell: cell, value: next));
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, GridGeom g, QueenState s) {
    final c = g.cell;
    final n = s.n;
    final bad = s.conflicts;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(7), seed: 6, radius: 10),
      const Color(0xFF7C4A6E),
      width: 2.5,
    );
    for (var i = 0; i < n * n; i++) {
      final r = g.rect(i);
      canvas.drawRect(r, inkFill(_tints[s.region[i] % _tints.length]));
      // Regions also differ by a small stitched letter.
      drawText(
        canvas,
        String.fromCharCode(65 + s.region[i]),
        r.topLeft + Offset(c * .17, c * .18),
        c * .24,
        color: const Color(0x99403830),
      );
      if (s.blots.contains(i)) {
        drawInked(
          canvas,
          inkCirclePath(r.center, c * .3, seed: i, amp: c * .09),
          Pz.ink,
        );
      } else if (s.cells[i] == 1) {
        if (bad.contains(i))
          drawHatch(canvas, r.deflate(2), color: Pz.brick, width: 1.5);
        drawCrown(canvas, r.center, c, bad.contains(i) ? Pz.brick : Pz.ochre);
      } else if (s.cells[i] == 2) {
        drawInkLine(
          canvas,
          r.center - Offset(c * .14, c * .14),
          r.center + Offset(c * .14, c * .14),
          color: Pz.inkSoft,
          seed: i,
        );
        drawInkLine(
          canvas,
          r.center + Offset(-c * .14, c * .14),
          r.center + Offset(c * .14, -c * .14),
          color: Pz.inkSoft,
          seed: i + 1,
        );
      }
    }
    for (var i = 0; i < n * n; i++) {
      final r = g.rect(i);
      final x = i % n;
      final y = i ~/ n;
      if (x < n - 1) {
        final wall = s.region[i] != s.region[i + 1];
        drawInkLine(
          canvas,
          r.topRight,
          r.bottomRight,
          width: wall ? 3 : .6,
          seed: i,
        );
      }
      if (y < n - 1) {
        final wall = s.region[i] != s.region[i + n];
        drawInkLine(
          canvas,
          r.bottomLeft,
          r.bottomRight,
          width: wall ? 3 : .6,
          seed: i + 90,
        );
      }
    }
    canvas.drawPath(inkRectPath(g.bounds, seed: 2, radius: 2), inkStroke(3));
    final hl = args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl.cell));
  }
}
