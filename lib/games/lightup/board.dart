import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

void drawBulb(Canvas canvas, Offset at, double s, {bool wrong = false}) {
  for (var k = 0; k < 6; k++) {
    final d = Offset(
      cos(-pi / 2 + (k - 2.5) * .7),
      sin(-pi / 2 + (k - 2.5) * .7),
    );
    drawInkLine(
      canvas,
      at + d * s * .3,
      at + d * s * .42,
      width: s * .05,
      color: wrong ? Pz.brick : Pz.ochre,
      seed: k,
    );
  }
  drawInked(
    canvas,
    inkCirclePath(at - Offset(0, s * .05), s * .2, seed: 6),
    wrong ? Pz.brick : const Color(0xFFF7D77A),
    width: s * .045,
  );
  drawInked(
    canvas,
    inkRectPath(
      Rect.fromCenter(
        center: at + Offset(0, s * .22),
        width: s * .18,
        height: s * .16,
      ),
      seed: 7,
      radius: 2,
    ),
    Pz.inkSoft,
    width: 1.4,
  );
  if (wrong)
    drawInkLine(
      canvas,
      at - Offset(s * .22, s * .25),
      at + Offset(s * .22, s * .15),
      width: s * .08,
    );
}

class AkariBoard extends StatelessWidget {
  const AkariBoard(this.args, {super.key});
  final BoardArgs<AkariState, AkariMove> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = GridGeom(box.biggest, s.w, s.h, margin: 10);
      return Touch(
        label: 'Room ${s.w} by ${s.h}. Tap: bulb, again: dot.',
        onTap: (p) {
          final cell = g.indexAt(p);
          if (cell == null) return;
          final hl = args.highlight;
          args.play((
            cell: cell,
            value: hl != null && hl.cell == cell
                ? hl.value
                : (s.cells[cell] + 1) % 3,
          ));
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, GridGeom g, AkariState s) {
    final c = g.cell;
    final lit = s.lit;
    final bad = s.conflicts;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(7), seed: 71, radius: 8),
      const Color(0xFF39434F),
      width: 3,
    );
    for (var i = 0; i < s.cells.length; i++) {
      final r = g.rect(i);
      if (s.floor(i)) {
        canvas.drawRect(
          r,
          inkFill(
            lit.contains(i) ? const Color(0xFFF9E7AE) : const Color(0xFFB9BEC6),
          ),
        );
        canvas.drawRect(r, inkStroke(.8, const Color(0x662B2622)));
        if (s.cells[i] == 1)
          drawBulb(canvas, r.center, c, wrong: bad.contains(i));
        if (s.cells[i] == 2)
          canvas.drawCircle(r.center, c * .09, inkFill(Pz.inkSoft));
      } else {
        drawInked(
          canvas,
          inkRectPath(r.deflate(1), seed: i, radius: 3),
          const Color(0xFF4A3F38),
          width: 1.6,
        );
        final need = int.tryParse(s.grid[i]);
        if (need != null) {
          final have = s.beside(i).where((j) => s.cells[j] == 1).length;
          drawText(
            canvas,
            '$need',
            r.center,
            c * .66,
            color: have == need
                ? const Color(0xFF9CC58A)
                : (have > need ? const Color(0xFFE88B72) : Pz.paper),
          );
          if (have == need)
            drawInkLine(
              canvas,
              r.bottomLeft + Offset(c * .28, -c * .14),
              r.bottomRight + Offset(-c * .28, -c * .14),
              color: Pz.paper,
            );
        }
      }
    }
    final hl = args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl.cell));
  }
}
