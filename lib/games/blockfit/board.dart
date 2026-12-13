import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const blockColours = [
  Pz.brick,
  Pz.ochre,
  Pz.sage,
  Pz.indigo,
  Pz.plum,
  Pz.teal,
  Color(0xFF8E6A45),
  Color(0xFF7D8A99),
];

/// Board above a tray with four slots per row.
class FitLayout {
  FitLayout(Size size, FitState s) {
    final rows = (s.pieces.length / 4).ceil();
    final slotH = min(84.0, size.height * .38 / rows);
    final trayTop = size.height - rows * slotH;
    grid = GridGeom(size, s.w, s.h, margin: 16, bottom: rows * slotH);
    final slotW = size.width / 4;
    slots = [
      for (var p = 0; p < s.pieces.length; p++)
        Rect.fromLTWH(
          (p % 4) * slotW + 3,
          trayTop + (p ~/ 4) * slotH + 2,
          slotW - 6,
          slotH - 4,
        ),
    ];
  }
  late final GridGeom grid;
  late final List<Rect> slots;
}

void drawBlock(
  Canvas canvas,
  Offset origin,
  double c,
  List<Cell> cells,
  int piece,
) {
  final colour = blockColours[piece % blockColours.length];
  for (final (x, y) in cells) {
    final r = Rect.fromLTWH(origin.dx + x * c, origin.dy + y * c, c, c);
    canvas.drawRect(r, inkFill(colour));
    // Edges only where the piece ends, so it reads as one shape without colour.
    for (final (dx, dy, a, b) in [
      (0, -1, r.topLeft, r.topRight),
      (1, 0, r.topRight, r.bottomRight),
      (0, 1, r.bottomLeft, r.bottomRight),
      (-1, 0, r.topLeft, r.bottomLeft),
    ]) {
      if (!cells.contains((x + dx, y + dy)))
        drawInkLine(canvas, a, b, width: max(1.6, c * .07), seed: x * 7 + y);
    }
  }
  final (x, y) = cells.first;
  if (c > 24)
    drawText(
      canvas,
      '${piece + 1}',
      origin + Offset((x + .5) * c, (y + .5) * c),
      c * .42,
      color: piece % blockColours.length == 1 ? Pz.ink : Pz.paper,
    );
}

class FitBoard extends StatefulWidget {
  const FitBoard(this.args, {super.key});
  final BoardArgs<FitState, FitMove> args;

  @override
  State<FitBoard> createState() => _FitBoardState();
}

class _FitBoardState extends State<FitBoard> {
  int? _picked;
  final Map<int, int> _turns = {};

  void _tap(FitLayout l, Offset p) {
    final s = widget.args.state;
    final hl = widget.args.highlight;
    for (var i = 0; i < s.pieces.length; i++) {
      if (l.slots[i].contains(p) && !s.placed.containsKey(i)) {
        setState(() {
          if (_picked == i)
            _turns[i] = ((_turns[i] ?? 0) + 1) % s.pieces[i].length;
          _picked = i;
        });
        return;
      }
    }
    final cell = l.grid.indexAt(p);
    if (cell == null) return;
    // A tap on a hinted square plays the hint itself.
    if (hl != null) {
      final cells = hl.origin < 0
          ? null
          : s.footprint(hl.piece, hl.origin, hl.turn);
      if (cells?.contains(cell) ?? s.pieceAt(cell) == hl.piece) {
        widget.args.play(hl);
        return;
      }
    }
    final there = s.pieceAt(cell);
    if (there != null) {
      if (widget.args.play((piece: there, origin: -1, turn: 0)))
        setState(() => _picked = there);
      return;
    }
    final piece = _picked;
    if (piece == null || s.placed.containsKey(piece)) return;
    final turn = _turns[piece] ?? 0;
    // The tapped square takes the first square of the top row of the piece.
    final shape = s.pieces[piece][turn];
    final (ax, ay) = shape.reduce(
      (a, b) => b.$2 < a.$2 || (b.$2 == a.$2 && b.$1 < a.$1) ? b : a,
    );
    final x = cell % s.w - ax, y = cell ~/ s.w - ay;
    if (x < 0 || y < 0) return;
    if (widget.args.play((piece: piece, origin: y * s.w + x, turn: turn)))
      setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = FitLayout(box.biggest, s);
      return Touch(
        label: '${s.placed.length} of ${s.pieces.length} pieces placed',
        onTap: (p) => _tap(l, p),
        painter: Draw((canvas, size) => _paint(canvas, l, s)),
      );
    },
  );

  void _paint(Canvas canvas, FitLayout l, FitState s) {
    final g = l.grid;
    final c = g.cell;
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(10), seed: 121, radius: 10),
      const Color(0xFFB98E5C),
      width: 3,
    );
    for (final i in s.board) {
      drawInked(
        canvas,
        inkRectPath(g.rect(i).deflate(1.5), seed: i, radius: 3),
        const Color(0xFF7A5330),
        width: 1,
      );
    }
    for (final e in s.placed.entries) {
      drawBlock(
        canvas,
        g.rect(e.value.$1).topLeft,
        c,
        s.pieces[e.key][e.value.$2],
        e.key,
      );
    }
    for (var i = 0; i < s.pieces.length; i++) {
      final slot = l.slots[i];
      drawInked(
        canvas,
        inkRectPath(slot, seed: i + 30),
        i == _picked ? const Color(0xFFF2D9A0) : const Color(0xFFFBF6E9),
        width: i == _picked ? 3 : 1.6,
      );
      if (s.placed.containsKey(i)) continue;
      final shape = s.pieces[i][_turns[i] ?? 0];
      final wide = 1 + shape.map((v) => v.$1).reduce(max),
          tall = 1 + shape.map((v) => v.$2).reduce(max);
      final k = min(
        18.0,
        min((slot.width - 10) / wide, (slot.height - 10) / tall),
      );
      drawBlock(
        canvas,
        slot.center - Offset(wide * k / 2, tall * k / 2),
        k,
        shape,
        i,
      );
      if (s.rotate && i == _picked)
        drawText(canvas, '↻', slot.topRight + const Offset(-10, 11), 18);
    }
    final hl = widget.args.highlight;
    if (hl != null) {
      if (hl.origin >= 0) {
        for (final i
            in s.footprint(hl.piece, hl.origin, hl.turn) ?? const <int>{}) {
          drawHighlight(canvas, g.rect(i));
        }
        drawHighlight(canvas, l.slots[hl.piece]);
      } else if (s.placed[hl.piece] case final at?) {
        for (final i in s.footprint(hl.piece, at.$1, at.$2)!) {
          drawHighlight(canvas, g.rect(i));
        }
      }
    }
  }
}
