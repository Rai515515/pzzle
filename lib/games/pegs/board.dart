import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

void drawPeg(Canvas canvas, Offset at, double c, {bool lifted = false}) {
  final top = at - Offset(0, c * (lifted ? .22 : .08));
  canvas.drawCircle(
    at + Offset(c * .06, c * .1),
    c * .28,
    inkFill(const Color(0x442B2622)),
  );
  drawInked(canvas, inkCirclePath(top, c * .3, seed: 5), Pz.brick);
  canvas.drawCircle(
    top - Offset(c * .09, c * .09),
    c * .07,
    inkFill(const Color(0x99F3ECDD)),
  );
}

class PegBoard extends StatefulWidget {
  const PegBoard(this.args, {super.key});
  final BoardArgs<PegState, Jump> args;

  @override
  State<PegBoard> createState() => _PegBoardState();
}

class _PegBoardState extends State<PegBoard> {
  int? _picked;

  void _tap(int? cell) {
    final s = widget.args.state;
    if (cell == null || !s.holes.contains(cell)) return;
    if (s.pegs.contains(cell))
      return setState(() => _picked = _picked == cell ? null : cell);
    final from = _picked;
    if (from == null) return;
    setState(() => _picked = null);
    widget.args.play((from: from, to: cell));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final g = GridGeom(box.biggest, s.w, s.h, margin: 14);
      return Ease<PegState>(
        state: s,
        still: widget.args.reducedMotion,
        builder: (from, t) => Touch(
        label: '${s.pegs.length} pegs left. Tap a peg, then a hole.',
        onTap: (p) => _tap(g.indexAt(p)),
        onDragStart: (p) => setState(() {
          final cell = g.indexAt(p);
          _picked = cell != null && s.pegs.contains(cell) ? cell : null;
        }),
        onDragUpdate: (p) => _last = p,
        onDragEnd: () {
          final cell = _last == null ? null : g.indexAt(_last!);
          _last = null;
          if (cell != null && !s.pegs.contains(cell)) _tap(cell);
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s, from, t)),
        ),
      );
    },
  );

  Offset? _last;

  void _paint(
    Canvas canvas,
    GridGeom g,
    PegState s,
    PegState? from,
    double t,
  ) {
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(10), seed: 101, radius: c),
      const Color(0xFFC9985F),
      width: 3,
    );
    for (final i in s.holes) {
      drawInked(
        canvas,
        inkCirclePath(g.center(i), c * .2, seed: i),
        const Color(0xFF7A5330),
        width: 1.6,
      );
      if (s.goal == i)
        canvas.drawPath(
          inkCirclePath(g.center(i), c * .42, seed: 2),
          inkStroke(3, Pz.ink),
        );
    }
    final gone = from == null ? <int>{} : from.pegs.difference(s.pegs);
    final came = from == null ? <int>{} : s.pegs.difference(from.pegs);
    for (final i in s.pegs) {
      var at = g.center(i);
      // A jump empties two holes and fills one; the jumper is two away.
      if (t < 1 && came.length == 1 && came.contains(i)) {
        for (final j in gone) {
          final dx = (j % s.w - i % s.w).abs(), dy = (j ~/ s.w - i ~/ s.w).abs();
          if (dx == 2 || dy == 2)
            at = Offset.lerp(g.center(j), at, t)! -
                Offset(0, c * .6 * 4 * t * (1 - t));
        }
      }
      drawPeg(canvas, at, c, lifted: i == _picked);
    }
    final hl = widget.args.highlight;
    if (hl != null) {
      canvas.drawPath(
        inkCirclePath(g.center(hl.from), c * .44),
        inkStroke(3.5, Pz.paper),
      );
      drawHighlight(canvas, g.rect(hl.to), color: Pz.paper);
    }
  }
}
