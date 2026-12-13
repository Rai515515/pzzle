import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const _inks = [Pz.indigo, Pz.brick, Pz.teal, Pz.plum, Pz.sage, Pz.ink];

GridGeom arrowGeom(Size size, ArrowState s) =>
    GridGeom(size, s.w, s.h, margin: 14, top: 34);

/// A fat ink stroke through [points] with a head pointing [dir].
void drawArrow(
  Canvas canvas,
  List<Offset> points,
  int dir,
  double c,
  Color color,
) {
  final d = Offset(
    const [0.0, 1.0, 0.0, -1.0][dir],
    const [-1.0, 0.0, 1.0, 0.0][dir],
  );
  final side = Offset(-d.dy, d.dx);
  final head = points.last;
  final line = Path();
  final tail = points.length == 1 ? head - d * c * .3 : points.first;
  line.moveTo(tail.dx, tail.dy);
  for (final p in points.skip(1)) {
    line.lineTo(p.dx, p.dy);
  }
  line.lineTo(head.dx, head.dy);
  canvas.drawPath(line, inkStroke(c * .2, color));
  drawInked(
    canvas,
    inkPolyPath(
      [
        head + d * c * .38,
        head - d * c * .04 + side * c * .27,
        head - d * c * .04 - side * c * .27,
      ],
      seed: dir,
      amp: c * .02,
    ),
    color,
    width: 2,
  );
}

class ArrowBoard extends StatelessWidget {
  const ArrowBoard(this.args, {super.key});
  final BoardArgs<ArrowState, int> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = arrowGeom(box.biggest, s);
      return Touch(
        label:
            '${s.arrows.length - s.gone.length} arrows left, ${s.hearts} hearts',
        onTap: (p) {
          final cell = g.indexAt(p);
          for (var k = 0; k < s.arrows.length; k++) {
            if (!s.gone.contains(k) && s.arrows[k].cells.contains(cell)) {
              args.play(k);
              return;
            }
          }
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, GridGeom g, ArrowState s) {
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(10), seed: 27, radius: 8),
      const Color(0xFFFBF8EE),
      width: 2.5,
    );
    for (var i = 0; i < s.w * s.h; i++) {
      canvas.drawCircle(g.center(i), 2, inkFill(const Color(0x665E7A8C)));
    }
    for (var h = 0; h < 3; h++) {
      final at = Offset(g.bounds.center.dx + (h - 1) * 30, g.bounds.top - 24);
      final heart = Path()
        ..moveTo(at.dx, at.dy + 10)
        ..cubicTo(
          at.dx - 18,
          at.dy - 2,
          at.dx - 8,
          at.dy - 14,
          at.dx,
          at.dy - 4,
        )
        ..cubicTo(
          at.dx + 8,
          at.dy - 14,
          at.dx + 18,
          at.dy - 2,
          at.dx,
          at.dy + 10,
        );
      drawInked(
        canvas,
        heart,
        h < s.hearts ? Pz.brick : Pz.paperDeep,
        width: 1.8,
      );
    }
    for (final i in s.stones) {
      drawInked(
        canvas,
        inkCirclePath(g.center(i), c * .34, seed: i, amp: c * .06),
        const Color(0xFF9A948A),
      );
    }
    for (final e in s.plates.entries) {
      final r = g.rect(e.key).deflate(c * .16);
      final up = e.value == '/';
      drawInkLine(
        canvas,
        up ? r.bottomLeft : r.topLeft,
        up ? r.topRight : r.bottomRight,
        width: c * .12,
        color: Pz.ochre,
        seed: e.key,
      );
      if (s.flip)
        canvas.drawPath(inkCirclePath(r.center, c * .11), inkStroke(2));
    }
    for (var k = 0; k < s.arrows.length; k++) {
      if (s.gone.contains(k)) continue;
      final a = s.arrows[k];
      drawArrow(
        canvas,
        [for (final i in a.cells) g.center(i)],
        a.dir,
        c,
        _inks[k % _inks.length],
      );
    }
    final hl = args.highlight;
    if (hl != null && !s.gone.contains(hl)) {
      for (final i in s.arrows[hl].cells) {
        drawHighlight(canvas, g.rect(i), color: Pz.ochre);
      }
    }
  }
}
