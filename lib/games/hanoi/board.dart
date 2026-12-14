import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Equal columns, one per peg.
class TowerLayout {
  TowerLayout(Size size, TowerState s)
    : width = size.width / s.pegs.length,
      disc = min(34.0, size.height * .6 / max(1, s.discs)),
      base = size.height * .78,
      height = size.height;
  final double width;
  final double disc;
  final double base;
  final double height;

  Rect column(int i) => Rect.fromLTWH(i * width, 0, width, height);
  Offset center(int i) => Offset((i + .5) * width, base - 60);
}

class TowerBoard extends StatefulWidget {
  const TowerBoard(this.args, {super.key});
  final BoardArgs<TowerState, TowerMove> args;

  @override
  State<TowerBoard> createState() => _TowerBoardState();
}

class _TowerBoardState extends State<TowerBoard> {
  int? _picked;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = TowerLayout(box.biggest, s);
      return Touch(
        label:
            'Pegs ${[for (final p in s.pegs) p.isEmpty ? 'empty' : p.join(' ')].join(', ')}',
        onTap: (p) {
          final peg = (p.dx / l.width).floor().clamp(0, s.pegs.length - 1);
          final from = _picked;
          if (from == null) {
            if (s.pegs[peg].isNotEmpty) setState(() => _picked = peg);
            return;
          }
          setState(() => _picked = null);
          if (from != peg) widget.args.play((from: from, to: peg));
        },
        painter: Draw((canvas, size) => _paint(canvas, size, l, s)),
      );
    },
  );

  void _paint(Canvas canvas, Size size, TowerLayout l, TowerState s) {
    const inks = [Pz.brick, Pz.ochre, Pz.sage, Pz.teal, Pz.indigo, Pz.plum];
    drawInked(
      canvas,
      inkRectPath(
        Rect.fromLTWH(6, l.base, size.width - 12, 16),
        seed: 71,
        radius: 5,
      ),
      const Color(0xFFC79A64),
      width: 2.6,
    );
    final most = max(1, s.discs);
    for (var i = 0; i < s.pegs.length; i++) {
      final x = l.center(i).dx;
      drawInked(
        canvas,
        inkRectPath(
          Rect.fromLTWH(
            x - 5,
            l.base - l.disc * (most + .8),
            10,
            l.disc * (most + .8),
          ),
          seed: i,
          radius: 4,
        ),
        const Color(0xFFC79A64),
      );
      if (i == s.goal) {
        drawInked(
          canvas,
          starPath(Offset(x, l.base + 40), 14, seed: 5),
          Pz.ochre,
        );
      }
      final peg = s.pegs[i];
      for (var d = 0; d < peg.length; d++) {
        final lift = _picked == i && d == peg.length - 1 ? l.disc * .8 : 0.0;
        final w = (l.width - 10) * (.34 + .66 * peg[d] / most);
        final r = Rect.fromCenter(
          center: Offset(x, l.base - l.disc * (d + .5) - lift),
          width: w,
          height: l.disc - 3,
        );
        drawInked(
          canvas,
          inkRectPath(r, seed: peg[d], radius: 8),
          inks[(peg[d] - 1) % inks.length],
        );
        drawText(
          canvas,
          '${peg[d]}',
          r.center,
          min(18, l.disc * .6),
          color: Pz.paper,
        );
      }
    }
    final hl = widget.args.highlight;
    if (hl != null) {
      drawHighlight(canvas, l.column(hl.from).deflate(4));
      drawHighlight(canvas, l.column(hl.to).deflate(4));
      drawText(
        canvas,
        '1',
        Offset(l.center(hl.from).dx, 16),
        20,
        color: Pz.brick,
      );
      drawText(
        canvas,
        '2',
        Offset(l.center(hl.to).dx, 16),
        20,
        color: Pz.brick,
      );
    }
  }
}
