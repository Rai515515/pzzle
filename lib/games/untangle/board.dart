import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Scales hole coordinates into the box.
class KnotLayout {
  KnotLayout(Size size, KnotState s) {
    final w = s.holes.map((h) => h.$1).reduce(max),
        h = s.holes.map((h) => h.$2).reduce(max);
    unit = min((size.width - 64) / max(1, w), (size.height - 64) / max(1, h));
    origin = Offset((size.width - w * unit) / 2, (size.height - h * unit) / 2);
    holes = [
      for (final p in s.holes) origin + Offset(p.$1 * unit, p.$2 * unit),
    ];
    radius = min(24, unit * .7);
  }
  late final double unit;
  late final double radius;
  late final Offset origin;
  late final List<Offset> holes;

  int? holeAt(Offset p) {
    var best = -1;
    var reach = max(28.0, radius * 1.3);
    for (var i = 0; i < holes.length; i++) {
      final d = (holes[i] - p).distance;
      if (d < reach) {
        best = i;
        reach = d;
      }
    }
    return best < 0 ? null : best;
  }
}

class KnotBoard extends StatefulWidget {
  const KnotBoard(this.args, {super.key});
  final BoardArgs<KnotState, DotMove> args;

  @override
  State<KnotBoard> createState() => _KnotBoardState();
}

class _KnotBoardState extends State<KnotBoard> {
  int? _dot;
  Offset? _finger;

  int? _dotIn(int? hole) {
    final n = hole == null ? -1 : widget.args.state.at.indexOf(hole);
    return n < 0 || widget.args.state.pinned.contains(n) ? null : n;
  }

  void _drop(int? hole) {
    final dot = _dot;
    setState(() {
      _dot = null;
      _finger = null;
    });
    if (dot != null && hole != null && hole != widget.args.state.at[dot])
      widget.args.play((dot: dot, hole: hole));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = KnotLayout(box.biggest, s);
      return Touch(
        label:
            '${s.tangled.length} tangled strings. Tap a dot, then a peg hole.',
        onTap: (p) {
          final hole = l.holeAt(p);
          final dot = _dotIn(hole);
          if (dot != null) {
            setState(() => _dot = _dot == dot ? null : dot);
          } else if (hole != null) {
            _drop(hole);
          }
        },
        onDragStart: (p) => setState(() => _dot = _dotIn(l.holeAt(p))),
        onDragUpdate: (p) => setState(() => _finger = p),
        onDragEnd: () {
          if (_finger != null) _drop(l.holeAt(_finger!));
        },
        painter: Draw((canvas, size) => _paint(canvas, size, l, s)),
      );
    },
  );

  void _paint(Canvas canvas, Size size, KnotLayout l, KnotState s) {
    final r = l.radius;
    final board = Rect.fromPoints(l.holes.first, l.holes.last)
        .expandToInclude(
          Rect.fromPoints(
            l.origin,
            l.holes.reduce((a, b) => Offset(max(a.dx, b.dx), max(a.dy, b.dy))),
          ),
        )
        .inflate(28);
    drawInked(
      canvas,
      inkRectPath(board, seed: 111, radius: 16),
      const Color(0xFFD9BF8F),
      width: 3,
    );
    for (final h in l.holes) {
      canvas.drawCircle(h, r * .2, inkFill(const Color(0xAA5A4330)));
    }
    final hl = widget.args.highlight;
    final pos = [
      for (var n = 0; n < s.at.length; n++)
        n == _dot && _finger != null ? _finger! : l.holes[s.at[n]],
    ];
    final bad = s.tangled;
    for (var i = 0; i < s.edges.length; i++) {
      final a = pos[s.edges[i].$1], b = pos[s.edges[i].$2];
      drawInkLine(
        canvas,
        a,
        b,
        width: bad.contains(i) ? 5 : 4,
        color: bad.contains(i) ? Pz.brick : Pz.sage,
        seed: i,
      );
      // Tangled strings are also knotted in the middle, not just red.
      if (bad.contains(i))
        canvas.drawPath(
          inkCirclePath(Offset.lerp(a, b, .5)!, 6, seed: i),
          inkStroke(2),
        );
    }
    for (var n = 0; n < s.at.length; n++) {
      drawInked(
        canvas,
        inkCirclePath(pos[n], r * (n == _dot ? .85 : .68), seed: n),
        s.pinned.contains(n) ? Pz.inkSoft : Pz.ochre,
        width: 2.5,
      );
      if (s.pinned.contains(n)) {
        drawInkLine(
          canvas,
          pos[n] + Offset(-r * .3, -r * .3),
          pos[n] + Offset(r * .3, r * .3),
          width: 3,
          color: Pz.paper,
        );
        drawInkLine(
          canvas,
          pos[n] + Offset(r * .3, -r * .3),
          pos[n] + Offset(-r * .3, r * .3),
          width: 3,
          color: Pz.paper,
        );
      } else {
        drawText(canvas, '${n + 1}', pos[n], r * .8);
      }
    }
    if (hl != null) {
      canvas.drawPath(inkCirclePath(pos[hl.dot], r), inkStroke(3.5, Pz.brick));
      drawHighlight(
        canvas,
        Rect.fromCircle(center: l.holes[hl.hole], radius: r * .8),
      );
    }
  }
}
