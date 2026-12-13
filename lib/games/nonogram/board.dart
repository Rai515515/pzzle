import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Clue margins on the left and top, mode switch underneath.
class NonoLayout {
  NonoLayout(Size size, NonoState s) {
    final leftSlots = s.rows.map((c) => c.length).fold(1, max);
    final topSlots = s.cols.map((c) => c.length).fold(1, max);
    final units = max(s.w + leftSlots * .62, 1.0);
    cell = min(
      (size.width - 16) / units,
      (size.height - 72) / (s.h + topSlots * .68),
    );
    clueW = cell * .62 * leftSlots;
    clueH = cell * .68 * topSlots;
    final total = Size(clueW + cell * s.w, clueH + cell * s.h);
    final top = (size.height - 64 - total.height) / 2;
    final left = (size.width - total.width) / 2;
    grid = GridGeom(size, s.w, s.h)
      ..cell = cell
      ..origin = Offset(left + clueW, top + clueH);
    fillKey = Rect.fromLTWH(size.width / 2 - 112, size.height - 58, 108, 50);
    crossKey = Rect.fromLTWH(size.width / 2 + 4, size.height - 58, 108, 50);
  }
  late final double cell;
  late final double clueW;
  late final double clueH;
  late final GridGeom grid;
  late final Rect fillKey;
  late final Rect crossKey;
}

class NonoBoard extends StatefulWidget {
  const NonoBoard(this.args, {super.key});
  final BoardArgs<NonoState, NonoMove> args;

  @override
  State<NonoBoard> createState() => _NonoBoardState();
}

class _NonoBoardState extends State<NonoBoard> {
  int _pen = 1;
  int? _painting;
  final Set<int> _touched = {};

  void _mark(NonoLayout l, Offset p) {
    final cell = l.grid.indexAt(p);
    final value = _painting;
    if (cell == null || value == null || !_touched.add(cell)) return;
    final current = widget.args.state.cells[cell];
    // A stroke only changes cells like the one it started on.
    if (value == 0 ? current != 0 : current == 0)
      widget.args.play((cell: cell, value: value));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = NonoLayout(box.biggest, s);
      return Touch(
        label: 'Picture grid, ${s.w} by ${s.h}',
        onTap: (p) {
          if (l.fillKey.contains(p)) return setState(() => _pen = 1);
          if (l.crossKey.contains(p)) return setState(() => _pen = 2);
          final cell = l.grid.indexAt(p);
          if (cell == null) return;
          final hl = widget.args.highlight;
          final pen = hl != null && hl.cell == cell ? hl.value : _pen;
          widget.args.play((cell: cell, value: s.cells[cell] == pen ? 0 : pen));
        },
        onDragStart: (p) {
          final cell = l.grid.indexAt(p);
          _touched.clear();
          _painting = cell == null
              ? null
              : (widget.args.state.cells[cell] == _pen ? 0 : _pen);
          _mark(l, p);
        },
        onDragUpdate: (p) => _mark(l, p),
        onDragEnd: () => _painting = null,
        painter: Draw((canvas, size) => _paint(canvas, l, s)),
      );
    },
  );

  void _paint(Canvas canvas, NonoLayout l, NonoState s) {
    final g = l.grid;
    final c = l.cell;
    // Graph paper pinned with tape.
    final sheet = Rect.fromLTRB(
      g.bounds.left - l.clueW - 4,
      g.bounds.top - l.clueH - 4,
      g.bounds.right + 4,
      g.bounds.bottom + 4,
    );
    drawInked(
      canvas,
      inkRectPath(sheet, seed: 3, radius: 4),
      const Color(0xFFFBF8EE),
    );
    for (final at in [sheet.topLeft, sheet.topRight]) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(at == sheet.topLeft ? -.7 : .7);
      canvas.drawRect(
        const Rect.fromLTWH(-18, -7, 36, 14),
        inkFill(const Color(0xAAE4CE8A)),
      );
      canvas.restore();
    }
    final solved = widget.args.solved;
    for (var i = 0; i < s.cells.length; i++) {
      final r = g.rect(i);
      if (s.cells[i] == 1) {
        canvas.drawPath(
          inkRectPath(r.deflate(1.5), seed: i, radius: 2),
          inkFill(solved ? Pz.teal : Pz.ink),
        );
      } else if (s.cells[i] == 2 && !solved) {
        drawInkLine(
          canvas,
          r.topLeft + Offset(c * .28, c * .28),
          r.bottomRight - Offset(c * .28, c * .28),
          color: Pz.inkSoft,
          seed: i,
        );
        drawInkLine(
          canvas,
          r.topRight + Offset(-c * .28, c * .28),
          r.bottomLeft + Offset(c * .28, -c * .28),
          color: Pz.inkSoft,
          seed: i + 1,
        );
      }
    }
    for (var i = 0; i <= s.w; i++) {
      final x = g.origin.dx + c * i;
      drawInkLine(
        canvas,
        Offset(x, g.bounds.top - l.clueH),
        Offset(x, g.bounds.bottom),
        width: i % 5 == 0 ? 1.8 : .7,
        color: const Color(0xFF5E7A8C),
        seed: i,
      );
    }
    for (var i = 0; i <= s.h; i++) {
      final y = g.origin.dy + c * i;
      drawInkLine(
        canvas,
        Offset(g.bounds.left - l.clueW, y),
        Offset(g.bounds.right, y),
        width: i % 5 == 0 ? 1.8 : .7,
        color: const Color(0xFF5E7A8C),
        seed: i + 20,
      );
    }
    String label(int v) => v == -1 ? '?' : '$v';
    for (var y = 0; y < s.h; y++) {
      final done = NonoState.satisfies(s.rowCells(y), s.rows[y]);
      final clue = s.rows[y].isEmpty ? const [0] : s.rows[y];
      for (var k = 0; k < clue.length; k++) {
        final at = Offset(
          g.bounds.left - (clue.length - k - .5) * c * .62,
          g.rect(y * s.w).center.dy,
        );
        drawText(
          canvas,
          label(clue[k]),
          at,
          c * .66,
          color: done ? const Color(0x66403830) : Pz.ink,
        );
      }
    }
    for (var x = 0; x < s.w; x++) {
      final done = NonoState.satisfies(s.colCells(x), s.cols[x]);
      final clue = s.cols[x].isEmpty ? const [0] : s.cols[x];
      for (var k = 0; k < clue.length; k++) {
        final at = Offset(
          g.rect(x).center.dx,
          g.bounds.top - (clue.length - k - .5) * c * .68,
        );
        drawText(
          canvas,
          label(clue[k]),
          at,
          c * .66,
          color: done ? const Color(0x66403830) : Pz.ink,
        );
      }
    }
    final hl = widget.args.highlight;
    if (hl != null) drawHighlight(canvas, g.rect(hl.cell));
    for (final (rect, value, name) in [
      (l.fillKey, 1, 'Ink'),
      (l.crossKey, 2, 'Cross'),
    ]) {
      drawInked(
        canvas,
        inkRectPath(rect, seed: value + 80),
        _pen == value ? Pz.ochre : Pz.paper,
        width: _pen == value ? 3 : 2,
      );
      drawText(canvas, name, rect.center + const Offset(12, 0), 22);
      final icon = Offset(rect.left + 24, rect.center.dy);
      if (value == 1) {
        canvas.drawRect(
          Rect.fromCircle(center: icon, radius: 8),
          inkFill(Pz.ink),
        );
      } else {
        drawInkLine(
          canvas,
          icon - const Offset(7, 7),
          icon + const Offset(7, 7),
          width: 3,
        );
        drawInkLine(
          canvas,
          icon + const Offset(-7, 7),
          icon + const Offset(7, -7),
          width: 3,
        );
      }
    }
  }
}
