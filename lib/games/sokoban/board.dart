import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Warehouse floor above four direction keys.
class SokoLayout {
  SokoLayout(Size size, SokoState s)
    : grid = GridGeom(size, s.w, s.h, bottom: 112) {
    final cx = size.width / 2;
    final top = size.height - 108;
    keys = [
      Rect.fromLTWH(cx - 30, top, 60, 50),
      Rect.fromLTWH(cx + 36, top + 54, 60, 50),
      Rect.fromLTWH(cx - 30, top + 54, 60, 50),
      Rect.fromLTWH(cx - 96, top + 54, 60, 50),
    ];
  }
  final GridGeom grid;
  late final List<Rect> keys;
}

class SokoBoard extends StatefulWidget {
  const SokoBoard(this.args, {super.key});
  final BoardArgs<SokoState, int> args;

  @override
  State<SokoBoard> createState() => _SokoBoardState();
}

class _SokoBoardState extends State<SokoBoard> {
  Offset _drag = Offset.zero;
  Offset? _last;

  int _direction(Offset d) =>
      d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? 1 : 3) : (d.dy > 0 ? 2 : 0);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final layout = SokoLayout(box.biggest, s);
      return Ease<SokoState>(
        state: s,
        still: widget.args.reducedMotion,
        builder: (from, t) => Touch(
        label: 'Warehouse. Swipe or use the arrow keys.',
        onTap: (p) {
          for (var d = 0; d < 4; d++) {
            if (layout.keys[d].contains(p)) {
              widget.args.play(d);
              return;
            }
          }
          final cell = layout.grid.indexAt(p);
          if (cell == null || cell == s.player) return;
          final off = layout.grid.center(cell) - layout.grid.center(s.player);
          widget.args.play(_direction(off));
        },
        onDragStart: (p) {
          _last = p;
          _drag = Offset.zero;
        },
        onDragUpdate: (p) {
          _drag += p - _last!;
          _last = p;
        },
        onDragEnd: () {
          if (_drag.distance > 18) widget.args.play(_direction(_drag));
        },
        painter: Draw((canvas, size) => _paint(canvas, layout, s, from, t)),
        ),
      );
    },
  );

  void _paint(
    Canvas canvas,
    SokoLayout layout,
    SokoState s,
    SokoState? from,
    double t,
  ) {
    final g = layout.grid;
    final c = g.cell;
    for (var i = 0; i < s.w * s.h; i++) {
      final r = g.rect(i);
      if (s.walls.contains(i)) {
        drawInked(
          canvas,
          inkRectPath(r.deflate(1), seed: i, radius: 4),
          const Color(0xFF8C6A55),
          width: 1.6,
        );
        drawInkLine(canvas, r.centerLeft, r.centerRight, width: 1, seed: i);
        drawInkLine(canvas, r.topCenter, r.center, width: 1, seed: i + 1);
      } else {
        canvas.drawRect(
          r,
          inkFill(
            (i % s.w + i ~/ s.w).isEven
                ? const Color(0xFFE3D6BB)
                : const Color(0xFFDCCDAE),
          ),
        );
      }
      if (s.goals.contains(i)) {
        canvas.drawPath(
          inkCirclePath(r.center, c * .2, seed: i),
          inkStroke(3, Pz.brick),
        );
        drawInkLine(
          canvas,
          r.center - Offset(c * .1, c * .1),
          r.center + Offset(c * .1, c * .1),
          color: Pz.brick,
        );
        drawInkLine(
          canvas,
          r.center + Offset(-c * .1, c * .1),
          r.center + Offset(c * .1, -c * .1),
          color: Pz.brick,
        );
      }
    }
    final left = from == null ? <int>{} : from.boxes.difference(s.boxes);
    final came = from == null ? <int>{} : s.boxes.difference(from.boxes);
    for (final i in s.boxes) {
      var r = g.rect(i);
      if (t < 1 && left.length == 1 && came.contains(i))
        r = Rect.lerp(g.rect(left.first), r, t)!;
      _crate(canvas, r.deflate(c * .09), s.goals.contains(i), i);
    }
    final keeper = from == null
        ? g.center(s.player)
        : Offset.lerp(g.center(from.player), g.center(s.player), t)!;
    _keeper(canvas, keeper, c, s.facing);
    final hl = widget.args.highlight;
    for (var d = 0; d < 4; d++) {
      final r = layout.keys[d];
      drawInked(canvas, inkRectPath(r, seed: d + 70), Pz.paper);
      final dir = Offset(
        SokoEngine.dx[d].toDouble(),
        SokoEngine.dy[d].toDouble(),
      );
      final side = Offset(-dir.dy, dir.dx);
      canvas.drawPath(
        inkPolyPath([
          r.center + dir * 13,
          r.center - dir * 8 + side * 12,
          r.center - dir * 8 - side * 12,
        ], seed: d),
        inkFill(Pz.ink),
      );
      if (hl == d) drawHighlight(canvas, r);
    }
    if (hl != null) {
      final x = s.player % s.w + SokoEngine.dx[hl];
      final y = s.player ~/ s.w + SokoEngine.dy[hl];
      if (x >= 0 && y >= 0 && x < s.w && y < s.h)
        drawHighlight(canvas, g.rect(y * s.w + x));
    }
  }

  void _crate(Canvas canvas, Rect r, bool home, int seed) {
    drawInked(
      canvas,
      inkRectPath(r, seed: seed, radius: 3),
      home ? Pz.sage : const Color(0xFFC9985F),
      width: 2.4,
    );
    final inner = r.deflate(r.width * .16);
    canvas.drawPath(
      inkRectPath(inner, seed: seed + 1, radius: 1),
      inkStroke(1.6),
    );
    drawInkLine(
      canvas,
      inner.bottomLeft,
      inner.topRight,
      width: 1.6,
      seed: seed,
    );
    if (home) {
      final p = r.center;
      canvas.drawCircle(p, r.width * .22, inkFill(Pz.paper));
      drawInkLine(
        canvas,
        p + Offset(-r.width * .12, 0),
        p + Offset(-r.width * .02, r.width * .1),
        width: 3,
      );
      drawInkLine(
        canvas,
        p + Offset(-r.width * .02, r.width * .1),
        p + Offset(r.width * .14, -r.width * .1),
        width: 3,
      );
    }
  }

  void _keeper(Canvas canvas, Offset at, double c, int facing) {
    drawInked(
      canvas,
      inkCirclePath(at + Offset(0, c * .12), c * .26, seed: 3),
      Pz.indigo,
    );
    final head = at - Offset(0, c * .14);
    drawInked(
      canvas,
      inkCirclePath(head, c * .2, seed: 5),
      const Color(0xFFF1CBA5),
    );
    drawInked(
      canvas,
      inkPolyPath([
        head + Offset(-c * .23, -c * .08),
        head + Offset(-c * .12, -c * .26),
        head + Offset(c * .14, -c * .25),
        head + Offset(c * .23, -c * .07),
      ], seed: 6),
      Pz.brick,
    );
    final look =
        Offset(
          SokoEngine.dx[facing].toDouble(),
          SokoEngine.dy[facing].toDouble(),
        ) *
        (c * .06);
    for (final side in [-1, 1]) {
      canvas.drawCircle(
        head + look + Offset(side * c * .07, c * .02),
        c * .028,
        inkFill(Pz.ink),
      );
    }
  }
}
