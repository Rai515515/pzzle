import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// The pond above four direction keys.
class IceLayout {
  IceLayout(Size size, IceState s)
    : grid = GridGeom(size, s.w, s.h, margin: 12, bottom: 112) {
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

class IceBoard extends StatefulWidget {
  const IceBoard(this.args, {super.key});
  final BoardArgs<IceState, int> args;

  @override
  State<IceBoard> createState() => _IceBoardState();
}

class _IceBoardState extends State<IceBoard> {
  int _chosen = 0;
  Offset _drag = Offset.zero;
  Offset? _last;

  int get _puck {
    final hl = widget.args.highlight;
    final n = widget.args.state.pucks.length;
    return hl != null ? hl ~/ 4 : (_chosen < n ? _chosen : 0);
  }

  void _go(int direction) => widget.args.play(_puck * 4 + direction);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = IceLayout(box.biggest, s);
      return Ease<IceState>(
        state: s,
        still: widget.args.reducedMotion,
        builder: (from, t) => Touch(
          label: 'Frozen pond. Swipe or use the arrow keys.',
          onTap: (p) {
            for (var d = 0; d < 4; d++) {
              if (l.keys[d].contains(p)) return _go(d);
            }
            final cell = l.grid.indexAt(p);
            final puck = cell == null ? -1 : s.pucks.indexOf(cell);
            if (puck >= 0) setState(() => _chosen = puck);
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
            if (_drag.distance <= 18) return;
            _go(
              _drag.dx.abs() > _drag.dy.abs()
                  ? (_drag.dx > 0 ? 1 : 3)
                  : (_drag.dy > 0 ? 2 : 0),
            );
          },
          painter: Draw((canvas, size) => _paint(canvas, l, s, from, t)),
        ),
      );
    },
  );

  void _paint(
    Canvas canvas,
    IceLayout l,
    IceState s,
    IceState? from,
    double t,
  ) {
    final g = l.grid;
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(8), seed: 91, radius: 10),
      const Color(0xFFD5E7EC),
      width: 3,
    );
    for (var i = 0; i < s.w * s.h; i++) {
      canvas.drawRect(g.rect(i), inkStroke(.8, const Color(0x332B2622)));
      if (s.sand.contains(i)) {
        drawInked(
          canvas,
          inkRectPath(g.rect(i).deflate(3), seed: i, radius: 6),
          const Color(0xFFE2C48F),
          width: 1.2,
        );
      }
      if (s.rocks.contains(i)) {
        drawInked(
          canvas,
          inkCirclePath(g.center(i), c * .38, seed: i),
          const Color(0xFF8C867D),
        );
      }
      if (s.gems.contains(i)) {
        drawInked(canvas, starPath(g.center(i), c * .28, seed: i), Pz.ochre);
      }
    }
    const inks = [Pz.brick, Pz.indigo];
    for (var k = 0; k < s.exits.length; k++) {
      canvas.drawRect(g.rect(s.exits[k]).deflate(5), inkStroke(4, inks[k]));
      drawText(
        canvas,
        s.exits.length > 1 ? '${k + 1}' : '',
        g.center(s.exits[k]),
        c * .4,
        color: inks[k],
      );
    }
    for (var k = 0; k < s.pucks.length; k++) {
      var at = g.center(s.pucks[k]);
      final was = from?.pucks[k];
      if (was != null && t < 1) at = Offset.lerp(g.center(was), at, t)!;
      drawInked(
        canvas,
        inkCirclePath(at, c * .34, seed: k + 3),
        inks[k],
        width: 2.6,
      );
      if (s.pucks.length > 1) {
        drawText(canvas, '${k + 1}', at, c * .4, color: Pz.paper);
        if (k == _puck) {
          canvas.drawPath(
            inkCirclePath(at, c * .44, seed: k),
            inkStroke(2.5, Pz.ink),
          );
        }
      }
    }
    const arrows = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
    for (var d = 0; d < 4; d++) {
      final key = l.keys[d];
      drawInked(canvas, inkRectPath(key, seed: d, radius: 10), Pz.paper);
      final a = arrows[d], side = Offset(-a.dy, a.dx);
      drawInked(
        canvas,
        inkPolyPath(
          [
            key.center + a * 12,
            key.center - a * 7 + side * 11,
            key.center - a * 7 - side * 11,
          ],
          seed: d,
          amp: 1,
        ),
        Pz.ink,
      );
    }
    final hl = widget.args.highlight;
    if (hl != null) {
      drawHighlight(canvas, l.keys[hl % 4]);
      drawHighlight(canvas, g.rect(s.pucks[hl ~/ 4]));
    }
  }
}
