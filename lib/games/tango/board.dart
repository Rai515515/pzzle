import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

void drawSun(Canvas canvas, Offset at, double s) {
  for (var k = 0; k < 8; k++) {
    final d = Offset(cos(k * pi / 4), sin(k * pi / 4));
    drawInkLine(
      canvas,
      at + d * s * .27,
      at + d * s * .4,
      width: s * .06,
      color: Pz.ochre,
      seed: k,
    );
  }
  drawInked(
    canvas,
    inkCirclePath(at, s * .21, seed: 3),
    Pz.ochre,
    width: s * .04,
  );
}

void drawMoon(Canvas canvas, Offset at, double s) {
  final r = s * .32;
  final moon = Path()
    ..moveTo(at.dx + r * .35, at.dy - r)
    ..cubicTo(
      at.dx - r * 1.5,
      at.dy - r * .9,
      at.dx - r * 1.5,
      at.dy + r * 1.1,
      at.dx + r * .65,
      at.dy + r * .9,
    )
    ..cubicTo(
      at.dx - r * .35,
      at.dy + r * .45,
      at.dx - r * .45,
      at.dy - r * .55,
      at.dx + r * .35,
      at.dy - r,
    );
  drawInked(canvas, moon, const Color(0xFFDCE1F0), width: s * .045);
}

class TangoBoard extends StatelessWidget {
  const TangoBoard(this.args, {super.key});
  final BoardArgs<TangoState, TangoMove> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = GridGeom(box.biggest, s.n, s.n, margin: 10);
      return Touch(
        label: 'Sun and moon grid ${s.n} by ${s.n}',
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

  void _paint(Canvas canvas, GridGeom g, TangoState s) {
    final c = g.cell;
    final bad = s.conflicts;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(8), seed: 17, radius: 12),
      const Color(0xFF3F5A8A),
      width: 3,
    );
    for (var i = 0; i < s.n * s.n; i++) {
      final r = g.rect(i);
      drawInked(
        canvas,
        inkRectPath(r.deflate(2), seed: i, radius: 6),
        s.given[i] ? const Color(0xFFE4D9C2) : const Color(0xFFFBF6E9),
        width: 1.4,
      );
      if (bad.contains(i))
        drawHatch(
          canvas,
          r.deflate(3),
          color: const Color(0x99B5523B),
          width: 2,
        );
      if (s.cells[i] == 1) drawSun(canvas, r.center, c);
      if (s.cells[i] == 2) drawMoon(canvas, r.center, c);
    }
    for (final (a, b, equal) in s.signs) {
      final at = (g.center(a) + g.center(b)) / 2;
      final wrong = bad.contains(a) && bad.contains(b);
      drawInked(
        canvas,
        inkCirclePath(at, c * .16, seed: a),
        Pz.paper,
        width: 1.5,
        line: wrong ? Pz.brick : Pz.ink,
      );
      drawText(canvas, equal ? '=' : '×', at, c * .3, font: Pz.body);
    }
    final hl = args.highlight;
    if (hl != null) {
      final r = g.rect(hl.cell);
      drawHighlight(canvas, r);
      // A faint preview of the symbol to place.
      if (s.cells[hl.cell] != hl.value) {
        canvas.saveLayer(r, Paint()..color = const Color(0x66000000));
        if (hl.value == 1) drawSun(canvas, r.center, c);
        if (hl.value == 2) drawMoon(canvas, r.center, c);
        canvas.restore();
      }
    }
  }
}
