import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

GridGeom seaGeom(Size size, BridgeState s) =>
    GridGeom(size, s.w, s.h, margin: 10);

Offset islandAt(GridGeom g, BridgeState s, int i) =>
    g.center(s.islands[i].y * s.w + s.islands[i].x);

class BridgeBoard extends StatefulWidget {
  const BridgeBoard(this.args, {super.key});
  final BoardArgs<BridgeState, BridgeMove> args;

  @override
  State<BridgeBoard> createState() => _BridgeBoardState();
}

class _BridgeBoardState extends State<BridgeBoard> {
  int? _picked;

  double _distance(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final t = (((p - a).dx * ab.dx + (p - a).dy * ab.dy) / ab.distanceSquared)
        .clamp(0.0, 1.0);
    return (p - a - ab * t).distance;
  }

  void _cycle(int a, int b) {
    final s = widget.args.state;
    final k = s.spans.indexOf(a < b ? (a, b) : (b, a));
    if (k < 0) return;
    final (x, y) = s.spans[k];
    final hl = widget.args.highlight;
    final count = hl != null && hl.a == x && hl.b == y
        ? hl.count
        : (s.built[k] + 1) % 3;
    widget.args.play((a: x, b: y, count: count));
  }

  void _tap(GridGeom g, Offset p) {
    final s = widget.args.state;
    for (var i = 0; i < s.islands.length; i++) {
      if ((islandAt(g, s, i) - p).distance < g.cell * .5) {
        final from = _picked;
        setState(() => _picked = from == null ? i : null);
        if (from != null && from != i) _cycle(from, i);
        return;
      }
    }
    var best = -1;
    var reach = g.cell * .55;
    for (var k = 0; k < s.spans.length; k++) {
      final d = _distance(
        p,
        islandAt(g, s, s.spans[k].$1),
        islandAt(g, s, s.spans[k].$2),
      );
      if (d < reach) {
        best = k;
        reach = d;
      }
    }
    if (best >= 0) _cycle(s.spans[best].$1, s.spans[best].$2);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final g = seaGeom(box.biggest, s);
      return Touch(
        label: 'Islands. Tap between two islands to add a bridge.',
        onTap: (p) => _tap(g, p),
        painter: Draw((canvas, size) => _paint(canvas, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, GridGeom g, BridgeState s) {
    final c = g.cell;
    final sea = g.bounds.inflate(8);
    drawInked(
      canvas,
      inkRectPath(sea, seed: 51, radius: 14),
      const Color(0xFFBBD5D6),
      width: 3,
    );
    for (var i = 0; i < s.w * s.h; i += 3) {
      final at = g.center(i);
      drawInkLine(
        canvas,
        at - Offset(c * .18, 0),
        at + Offset(c * .18, -c * .06),
        width: 1,
        color: const Color(0x882F7F7A),
        seed: i,
      );
    }
    final hl = widget.args.highlight;
    for (var k = 0; k < s.spans.length; k++) {
      final (a, b) = s.spans[k];
      final p = islandAt(g, s, a), q = islandAt(g, s, b);
      final d = (q - p) / (q - p).distance;
      final side = Offset(-d.dy, d.dx) * (c * .1);
      final offsets = switch (s.built[k]) {
        1 => [Offset.zero],
        2 => [side, -side],
        _ => const <Offset>[],
      };
      for (final o in offsets) {
        drawInkLine(
          canvas,
          p + o,
          q + o,
          width: c * .11,
          color: const Color(0xFF8E6A45),
          seed: k,
        );
        drawInkLine(canvas, p + o, q + o, width: 1.2, seed: k + 1);
      }
      if (hl != null && hl.a == a && hl.b == b) {
        drawInkLine(
          canvas,
          p,
          q,
          width: c * .22,
          color: const Color(0x88D39B2A),
          seed: k,
        );
      }
    }
    for (var i = 0; i < s.islands.length; i++) {
      final at = islandAt(g, s, i);
      final have = s.degree(i), need = s.islands[i].need;
      drawInked(
        canvas,
        inkCirclePath(at, c * .42, seed: i, amp: c * .04),
        const Color(0xFFE8D3AC),
        width: 2,
      );
      final done = have == need;
      drawInked(
        canvas,
        inkCirclePath(at, c * .29, seed: i + 3),
        done ? Pz.sage : (have > need ? Pz.brick : Pz.paper),
      );
      drawText(
        canvas,
        '$need',
        at,
        c * .46,
        color: done || have > need ? Pz.paper : Pz.ink,
      );
      // A tick or cross so the state does not rest on colour.
      if (done)
        drawInkLine(
          canvas,
          at + Offset(-c * .12, c * .34),
          at + Offset(c * .12, c * .34),
          width: 3,
        );
      if (_picked == i)
        canvas.drawPath(inkCirclePath(at, c * .46), inkStroke(3, Pz.brick));
    }
  }
}
