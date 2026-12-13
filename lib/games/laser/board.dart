import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

void drawMirror(Canvas canvas, Offset at, double c, int kind) {
  final d = Offset(c * .34, kind.isOdd ? -c * .34 : c * .34);
  if (kind < 3) {
    drawInkLine(canvas, at - d, at + d, width: c * .16, seed: kind);
    drawInkLine(
      canvas,
      at - d,
      at + d,
      width: c * .07,
      color: const Color(0xFFCBE0EE),
      seed: kind,
    );
  } else {
    // Half silvered: two thin parallel strokes.
    final side = Offset(-d.dy, d.dx) * .16;
    for (final o in [side, -side]) {
      drawInkLine(
        canvas,
        at - d + o,
        at + d + o,
        width: c * .06,
        color: Pz.plum,
        seed: kind,
      );
    }
  }
}

void drawStar(Canvas canvas, Offset at, double r, bool lit) {
  final points = [
    for (var i = 0; i < 10; i++)
      at +
          Offset(cos(-pi / 2 + i * pi / 5), sin(-pi / 2 + i * pi / 5)) *
              (i.isEven ? r : r * .48),
  ];
  drawInked(
    canvas,
    inkPolyPath(points, seed: 9, amp: r * .03),
    lit ? Pz.ochre : Pz.paper,
    width: 2,
  );
}

/// Board above a line that counts the pieces in hand.
GridGeom laserGeom(Size size, LaserState s) =>
    GridGeom(size, s.w, s.h, margin: 10, bottom: 44);

class LaserBoard extends StatelessWidget {
  const LaserBoard(this.args, {super.key});
  final BoardArgs<LaserState, LaserMove> args;

  void _tap(GridGeom g, Offset p) {
    final s = args.state;
    final cell = g.indexAt(p);
    if (cell == null) return;
    final hl = args.highlight;
    if (hl != null && hl.cell == cell) {
      args.play(hl);
      return;
    }
    // Next piece in the cycle that is still in hand, ending with empty.
    final now = s.placed[cell] ?? 0;
    for (var step = 1; step <= 5; step++) {
      final kind = (now + step) % 5;
      final spare =
          kind == 0 ||
          (kind < 3
                  ? s.mirrorsLeft + (now == 1 || now == 2 ? 1 : 0)
                  : s.splittersLeft + (now > 2 ? 1 : 0)) >
              0;
      if (spare && args.play((cell: cell, kind: kind))) return;
      if (s.walls.contains(cell) || s.targets.contains(cell)) return;
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = args.state;
      final g = laserGeom(box.biggest, s);
      return Touch(
        label:
            '${s.trace().$2.intersection(s.targets).length} of ${s.targets.length} stars lit. Tap to place a mirror.',
        onTap: (p) => _tap(g, p),
        painter: Draw((canvas, size) => _paint(canvas, size, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, Size size, GridGeom g, LaserState s) {
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(8), seed: 131, radius: 8),
      const Color(0xFF2F3A55),
      width: 3,
    );
    for (var i = 0; i < s.w * s.h; i++) {
      canvas.drawRect(g.rect(i), inkStroke(.8, const Color(0x55F3ECDD)));
      if (s.walls.contains(i) && i != s.source)
        drawInked(
          canvas,
          inkRectPath(g.rect(i).deflate(3), seed: i, radius: 4),
          const Color(0xFF8A7B68),
        );
    }
    final (segments, lit) = s.trace();
    for (final (a, b) in segments) {
      canvas.drawLine(
        g.center(a),
        g.center(b),
        inkStroke(c * .2, const Color(0x55FF8A6B)),
      );
      canvas.drawLine(
        g.center(a),
        g.center(b),
        inkStroke(max(2, c * .07), const Color(0xFFFF8A6B)),
      );
    }
    final at = g.center(s.source);
    final toward = const [
      Offset(0, -1),
      Offset(1, 0),
      Offset(0, 1),
      Offset(-1, 0),
    ][s.dir];
    drawInked(canvas, inkCirclePath(at, c * .3, seed: 3), Pz.ochre);
    drawInkLine(canvas, at, at + toward * c * .48, width: c * .16);
    for (final i in s.targets) {
      drawStar(canvas, g.center(i), c * .34, lit.contains(i));
    }
    for (final e in s.placed.entries) {
      drawMirror(canvas, g.center(e.key), c, e.value);
    }
    final hl = args.highlight;
    if (hl != null) {
      drawHighlight(canvas, g.rect(hl.cell), color: Pz.ochre);
      if (hl.kind > 0 && s.placed[hl.cell] != hl.kind)
        drawMirror(canvas, g.center(hl.cell), c * .8, hl.kind);
    }
    final y = size.height - 22;
    var x = size.width / 2 - (s.splitters > 0 ? 80 : 30);
    for (final (kind, left) in [
      (1, s.mirrorsLeft),
      if (s.splitters > 0) (3, s.splittersLeft),
    ]) {
      drawInked(
        canvas,
        inkRectPath(
          Rect.fromCenter(center: Offset(x, y), width: 38, height: 38),
          seed: kind,
        ),
        Pz.paperDeep,
        width: 1.5,
      );
      drawMirror(canvas, Offset(x, y), 38, kind);
      drawText(canvas, 'x $left', Offset(x + 42, y), 22);
      x += 100;
    }
  }
}
