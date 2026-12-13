import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const _digits = [
  Pz.ink,
  Pz.indigo,
  Pz.sage,
  Pz.brick,
  Pz.plum,
  Pz.ochre,
  Pz.teal,
  Pz.ink,
  Pz.ink,
];

class MineLayout {
  MineLayout(Size size, MineState s)
    : grid = GridGeom(size, s.w, s.h, margin: 10, bottom: 62) {
    digKey = Rect.fromLTWH(size.width / 2 - 112, size.height - 56, 108, 50);
    flagKey = Rect.fromLTWH(size.width / 2 + 4, size.height - 56, 108, 50);
  }
  final GridGeom grid;
  late final Rect digKey;
  late final Rect flagKey;
}

void drawFlag(Canvas canvas, Offset at, double s) {
  drawInkLine(
    canvas,
    at + Offset(-s * .12, -s * .3),
    at + Offset(-s * .12, s * .3),
    width: s * .07,
  );
  drawInked(
    canvas,
    inkPolyPath(
      [
        at + Offset(-s * .12, -s * .3),
        at + Offset(s * .28, -s * .16),
        at + Offset(-s * .12, -s * .02),
      ],
      seed: 5,
      amp: .5,
    ),
    Pz.brick,
    width: s * .05,
  );
  drawInkLine(
    canvas,
    at + Offset(-s * .28, s * .3),
    at + Offset(s * .06, s * .3),
    width: s * .08,
  );
}

void drawMine(Canvas canvas, Offset at, double s) {
  for (var k = 0; k < 8; k++) {
    final d = Offset(cos(k * pi / 4), sin(k * pi / 4));
    drawInkLine(canvas, at, at + d * s * .34, width: s * .07, seed: k);
  }
  drawInked(canvas, inkCirclePath(at, s * .22, seed: 4), Pz.ink);
  canvas.drawCircle(at - Offset(s * .07, s * .07), s * .05, inkFill(Pz.paper));
}

class MineBoard extends StatefulWidget {
  const MineBoard(this.args, {super.key});
  final BoardArgs<MineState, MineMove> args;

  @override
  State<MineBoard> createState() => _MineBoardState();
}

class _MineBoardState extends State<MineBoard> {
  int _tool = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = MineLayout(box.biggest, s);
      return GestureDetector(
        onLongPressStart: (d) {
          final cell = l.grid.indexAt(d.localPosition);
          if (cell != null) widget.args.play((cell: cell, action: 1));
        },
        child: Touch(
          label: 'Minefield, ${s.mines.length} mines. Long press to flag.',
          onTap: (p) {
            if (l.digKey.contains(p)) return setState(() => _tool = 0);
            if (l.flagKey.contains(p)) return setState(() => _tool = 1);
            final cell = l.grid.indexAt(p);
            if (cell != null) widget.args.play((cell: cell, action: _tool));
          },
          painter: Draw((canvas, size) => _paint(canvas, l, s)),
        ),
      );
    },
  );

  void _paint(Canvas canvas, MineLayout l, MineState s) {
    final g = l.grid;
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(8), seed: 31, radius: 16),
      const Color(0xFF8E7048),
      width: 3,
    );
    for (var i = 0; i < s.w * s.h; i++) {
      final r = g.rect(i);
      if (s.holes.contains(i)) {
        canvas.drawRect(r, inkFill(const Color(0xFF9DBFC4)));
        for (final dy in [-.16, .14]) {
          final y = r.center.dy + c * dy;
          drawInkLine(
            canvas,
            Offset(r.left + c * .2, y),
            Offset(r.right - c * .2, y),
            color: Pz.teal,
            seed: i,
          );
        }
      } else if (s.shown.contains(i)) {
        canvas.drawRect(r, inkFill(const Color(0xFFEADDBE)));
        canvas.drawPath(
          inkRectPath(r.deflate(1), seed: i, radius: 2),
          inkStroke(.8, const Color(0x66704A24)),
        );
        final n = s.number(i);
        if (n > 0) drawText(canvas, '$n', r.center, c * .68, color: _digits[n]);
      } else {
        drawInked(
          canvas,
          inkRectPath(r.deflate(1.5), seed: i, radius: c * .2),
          (i % s.w + i ~/ s.w).isEven
              ? const Color(0xFF93AE75)
              : const Color(0xFF85A168),
          width: 1.5,
        );
        drawInkLine(
          canvas,
          r.center + Offset(-c * .16, c * .2),
          r.center + Offset(-c * .1, c * .06),
          color: const Color(0xFF4F6B3D),
          seed: i,
        );
        drawInkLine(
          canvas,
          r.center + Offset(-c * .06, c * .2),
          r.center + Offset(c * .02, c * .04),
          color: const Color(0xFF4F6B3D),
          seed: i + 3,
        );
        if (s.flags.contains(i)) drawFlag(canvas, r.center, c);
        if (s.boom != null && s.mines.contains(i))
          drawMine(canvas, r.center, c);
      }
    }
    final hl = widget.args.highlight;
    if (hl != null)
      drawHighlight(
        canvas,
        g.rect(hl.cell),
        color: hl.action == 0 ? const Color(0xFFF7D77A) : Pz.brick,
      );
    final left = s.mines.length - s.flags.length;
    for (final (rect, tool, name) in [
      (l.digKey, 0, 'Dig'),
      (l.flagKey, 1, 'Flag $left'),
    ]) {
      drawInked(
        canvas,
        inkRectPath(rect, seed: tool + 90),
        _tool == tool ? Pz.ochre : Pz.paper,
        width: _tool == tool ? 3 : 2,
      );
      drawText(canvas, name, rect.center + const Offset(12, 0), 21);
      final icon = Offset(rect.left + 22, rect.center.dy);
      if (tool == 1) {
        drawFlag(canvas, icon, 34);
      } else {
        drawInkLine(
          canvas,
          icon + const Offset(-8, 10),
          icon + const Offset(4, -4),
          width: 4,
        );
        drawInked(
          canvas,
          inkPolyPath([
            icon + const Offset(0, -10),
            icon + const Offset(11, -8),
            icon + const Offset(8, 3),
          ], seed: 2),
          Pz.inkSoft,
        );
      }
    }
  }
}
