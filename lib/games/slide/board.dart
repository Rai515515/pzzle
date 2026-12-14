import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

GridGeom slideGeom(Size size, SlideState s) =>
    GridGeom(size, s.w, s.h, margin: 20);

class SlideBoard extends StatelessWidget {
  const SlideBoard(this.args, {super.key});
  final BoardArgs<SlideState, int> args;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = slideGeom(box.biggest, s);
      return Ease<SlideState>(
        state: s,
        still: args.reducedMotion,
        builder: (from, t) => Touch(
          label: 'Tiles ${s.tiles.join(' ')}. Tap a tile beside the gap.',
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
    SlideState s,
    SlideState? from,
    double t,
  ) {
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(10), seed: 61, radius: 12),
      Pz.paperDeep,
      width: 3,
    );
    for (var i = 0; i < s.tiles.length; i++) {
      final n = s.tiles[i];
      if (n == 0) continue;
      var r = g.rect(i);
      // The tile just pushed glides from where it was.
      final was = from?.tiles.indexOf(n);
      if (was != null && was >= 0 && was != i && t < 1) {
        r = r.shift((g.center(was) - g.center(i)) * (1 - t));
      }
      drawInked(
        canvas,
        inkRectPath(r.deflate(3), seed: n, radius: 10),
        n == (i + 1) % s.tiles.length ? const Color(0xFFCBD8B8) : Pz.paper,
      );
      drawText(canvas, '$n', r.center, g.cell * .42);
    }
    final hl = args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl));
  }
}
