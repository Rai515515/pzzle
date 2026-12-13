import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

class LampBoard extends StatelessWidget {
  const LampBoard(this.args, {super.key});
  final BoardArgs<LampState, int> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = GridGeom(box.biggest, s.w, s.h, margin: 16);
      return Touch(
        label: '${s.lit.where((v) => v).length} lamps lit',
        onTap: (p) {
          final cell = g.indexAt(p);
          if (cell != null) args.play(cell);
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, GridGeom g, LampState s) {
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(10), seed: 14, radius: 14),
      const Color(0xFF39434F),
      width: 3,
    );
    if (s.wrap) {
      // Open edges: the slate continues on the far side.
      for (var x = 0.0; x < g.bounds.width; x += 22) {
        for (final y in [g.bounds.top - 5, g.bounds.bottom + 5]) {
          canvas.drawCircle(
            Offset(g.bounds.left + x + 11, y),
            2.5,
            inkFill(Pz.paper),
          );
        }
      }
    }
    for (var i = 0; i < s.lit.length; i++) {
      final r = g.rect(i);
      final at = r.center;
      final stone = s.stones.contains(i);
      if (stone) {
        drawInked(
          canvas,
          inkPolyPath(
            [
              r.topLeft + Offset(c * .18, c * .08),
              r.topRight + Offset(-c * .08, c * .2),
              r.bottomRight - Offset(c * .2, c * .08),
              r.bottomLeft + Offset(c * .08, -c * .16),
            ],
            seed: i,
            amp: c * .06,
          ),
          const Color(0xFF9A948A),
        );
      } else {
        drawInked(
          canvas,
          inkRectPath(r.deflate(3), seed: i, radius: 8),
          const Color(0xFF4A5563),
          width: 1.6,
        );
      }
      if (s.lit[i]) {
        canvas.drawCircle(at, c * .4, inkFill(const Color(0x55F2C14E)));
        for (var k = 0; k < 8; k++) {
          final d = Offset(cos(k * pi / 4), sin(k * pi / 4));
          drawInkLine(
            canvas,
            at + d * c * .29,
            at + d * c * .4,
            width: 2.2,
            color: const Color(0xFFF2C14E),
            seed: i + k,
          );
        }
        drawInked(
          canvas,
          inkCirclePath(at, c * .23, seed: i),
          const Color(0xFFF7D77A),
          width: 2,
        );
      } else {
        drawInked(
          canvas,
          inkCirclePath(at, c * .23, seed: i),
          const Color(0xFF6B7482),
          width: 2,
        );
      }
      // Wiring glyph shows which neighbours this board flips.
      if (s.diagonal && !stone) {
        drawInkLine(
          canvas,
          at - Offset(c * .1, c * .1),
          at + Offset(c * .1, c * .1),
          width: 1.6,
        );
        drawInkLine(
          canvas,
          at + Offset(-c * .1, c * .1),
          at + Offset(c * .1, -c * .1),
          width: 1.6,
        );
      }
    }
    final hl = args.highlight;
    if (hl != null)
      drawHighlight(canvas, g.rect(hl), color: const Color(0xFFF3ECDD));
    if (hl != null)
      canvas.drawPath(
        inkCirclePath(g.center(hl), c * .36),
        inkStroke(3, Pz.brick),
      );
  }
}
