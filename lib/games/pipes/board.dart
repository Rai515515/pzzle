import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

void drawPipe(Canvas canvas, Offset at, double c, int mask, bool wet) {
  final water = wet ? Pz.teal : const Color(0xFFB7AE9C);
  final ends = <Offset>[
    if (mask & 1 != 0) at + Offset(0, -c / 2),
    if (mask & 2 != 0) at + Offset(c / 2, 0),
    if (mask & 4 != 0) at + Offset(0, c / 2),
    if (mask & 8 != 0) at + Offset(-c / 2, 0),
  ];
  for (final e in ends) {
    canvas.drawLine(at, e, inkStroke(c * .3)..strokeCap = StrokeCap.butt);
  }
  canvas.drawCircle(at, c * .15, inkFill(Pz.ink));
  for (final e in ends) {
    canvas.drawLine(
      at,
      e,
      inkStroke(c * .2, water)..strokeCap = StrokeCap.butt,
    );
  }
  canvas.drawCircle(at, c * .1, inkFill(water));
  // Ripples mark water without relying on colour.
  if (wet) {
    for (final e in ends) {
      canvas.drawCircle(Offset.lerp(at, e, .6)!, c * .025, inkFill(Pz.paper));
    }
  }
}

class PipeBoard extends StatelessWidget {
  const PipeBoard(this.args, {super.key});
  final BoardArgs<PipeState, int> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = GridGeom(box.biggest, s.w, s.h, margin: 14);
      return Ease<PipeState>(
        state: s,
        still: args.reducedMotion,
        builder: (from, t) => Touch(
        label:
            '${s.wet.length} of ${s.tiles.length} pipes filled. Tap to turn.',
        onTap: (p) {
          final cell = g.indexAt(p);
          if (cell != null) args.play(cell);
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s, from, t)),
        ),
      );
    },
  );

  void _paint(
    Canvas canvas,
    GridGeom g,
    PipeState s,
    PipeState? from,
    double t,
  ) {
    final c = g.cell;
    final wet = s.wet;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(10), seed: 81, radius: 10),
      const Color(0xFF3F5A8A),
      width: 3,
    );
    for (var i = 0; i < s.tiles.length; i++) {
      final r = g.rect(i);
      drawInked(
        canvas,
        inkRectPath(r.deflate(1), seed: i, radius: 3),
        const Color(0xFFE7ECF3),
        width: 1,
        line: const Color(0x883F5A8A),
      );
      canvas.save();
      if (from != null && t < 1 && from.tiles[i] != s.tiles[i]) {
        // A quarter turn back for a move, forward again for an undo.
        final undone = PipeState.turn(s.tiles[i]) == from.tiles[i];
        canvas.translate(r.center.dx, r.center.dy);
        canvas.rotate((undone ? 1 : -1) * (1 - t) * 1.5707963);
        canvas.translate(-r.center.dx, -r.center.dy);
      }
      drawPipe(canvas, r.center, c, s.tiles[i], wet.contains(i));
      canvas.restore();
      final m = s.tiles[i];
      final leaf = m == 1 || m == 2 || m == 4 || m == 8;
      if (i == s.source) {
        drawInked(
          canvas,
          inkRectPath(
            Rect.fromCircle(center: r.center, radius: c * .24),
            seed: 3,
          ),
          Pz.ochre,
        );
        canvas.drawCircle(r.center, c * .08, inkFill(Pz.ink));
      } else if (leaf) {
        drawInked(
          canvas,
          inkCirclePath(r.center, c * .22, seed: i),
          wet.contains(i) ? const Color(0xFF8FD0C8) : Pz.paper,
          width: 2,
        );
      }
    }
    if (s.wrap) {
      for (var x = g.bounds.left + 8; x < g.bounds.right; x += 20) {
        for (final y in [g.bounds.top - 5, g.bounds.bottom + 5]) {
          canvas.drawCircle(Offset(x, y), 2.4, inkFill(Pz.paper));
        }
      }
    }
    final hl = args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl), color: Pz.ochre);
  }
}
