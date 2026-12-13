import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const flowColours = [Pz.brick, Pz.indigo, Pz.ochre, Pz.sage, Pz.plum, Pz.teal];

class FlowBoard extends StatefulWidget {
  const FlowBoard(this.args, {super.key});
  final BoardArgs<FlowState, FlowMove> args;

  @override
  State<FlowBoard> createState() => _FlowBoardState();
}

class _FlowBoardState extends State<FlowBoard> {
  int? _colour;
  List<int> _draft = const [];

  void _start(GridGeom g, Offset p) {
    final s = widget.args.state;
    final cell = g.indexAt(p);
    if (cell == null) return;
    final colour = s.endpoint(cell);
    if (colour == null) return;
    setState(() {
      _colour = colour;
      _draft = [cell];
    });
  }

  void _extend(GridGeom g, Offset p) {
    final s = widget.args.state;
    final colour = _colour;
    final cell = g.indexAt(p);
    if (colour == null || cell == null || _draft.isEmpty || cell == _draft.last)
      return;
    final back = _draft.indexOf(cell);
    if (back >= 0) {
      setState(() => _draft = _draft.sublist(0, back + 1));
      return;
    }
    // Nothing grows past the twin endpoint.
    if (_draft.length > 1 && s.endpoint(_draft.last) == colour) return;
    final end = s.endpoint(cell);
    if (!s.adjacent(_draft.last, cell) ||
        s.walls.contains(cell) ||
        (end != null && end != colour))
      return;
    setState(() => _draft = [..._draft, cell]);
  }

  void _finish() {
    final s = widget.args.state;
    final colour = _colour;
    final draft = _draft;
    setState(() {
      _colour = null;
      _draft = const [];
    });
    if (colour != null &&
        draft.length > 1 &&
        s.endpoint(draft.last) == colour) {
      widget.args.play((colour: colour, cells: draft));
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final g = GridGeom(box.biggest, s.w, s.h, margin: 12);
      return Touch(
        label: 'Flow board. Drag between matching numbers.',
        onTap: (p) {
          final cell = g.indexAt(p);
          if (cell == null) return;
          final colour = s.endpoint(cell);
          if (colour != null && s.paths[colour].isNotEmpty)
            widget.args.play((colour: colour, cells: const []));
        },
        onDragStart: (p) => _start(g, p),
        onDragUpdate: (p) => _extend(g, p),
        onDragEnd: _finish,
        painter: Draw((canvas, size) => _paint(canvas, g, s)),
      );
    },
  );

  void _paint(Canvas canvas, GridGeom g, FlowState s) {
    final c = g.cell;
    // Cork board in a wooden frame.
    drawInked(
      canvas,
      inkRectPath(g.bounds.inflate(9), seed: 12, radius: 12),
      const Color(0xFFA9815A),
      width: 2.5,
    );
    canvas.drawRect(g.bounds, inkFill(const Color(0xFFE8D3AC)));
    for (var i = 0; i < s.w * s.h * 5; i++) {
      final at =
          g.origin +
          Offset(
            wobble(3, i, .5) + .5,
            wobble(7, i, .5) + .5,
          ).scale(g.bounds.width, g.bounds.height);
      canvas.drawCircle(at, 1.2, inkFill(const Color(0x55805A32)));
    }
    for (var i = 0; i < s.w * s.h; i++) {
      final r = g.rect(i);
      canvas.drawPath(
        inkRectPath(r.deflate(1.5), seed: i, radius: 3),
        inkStroke(1, const Color(0x55704A24)),
      );
      if (s.walls.contains(i)) {
        drawInked(
          canvas,
          inkCirclePath(r.center, c * .36, seed: i, amp: c * .07),
          Pz.ink,
        );
        canvas.drawCircle(
          r.center + Offset(c * .3, c * .3),
          c * .07,
          inkFill(Pz.ink),
        );
      }
    }
    final hl = widget.args.highlight;
    if (hl != null) {
      for (final cell in hl.cells) {
        canvas.drawRect(
          g.rect(cell).deflate(3),
          inkFill(flowColours[hl.colour].withValues(alpha: .28)),
        );
      }
    }
    for (var k = 0; k < s.pairs.length; k++) {
      final cells = k == _colour ? _draft : s.paths[k];
      if (cells.length < 2) continue;
      final path = Path()
        ..moveTo(g.center(cells.first).dx, g.center(cells.first).dy);
      for (var i = 1; i < cells.length; i++) {
        path.lineTo(g.center(cells[i]).dx, g.center(cells[i]).dy);
      }
      canvas.drawPath(path, inkStroke(c * .34, Pz.ink));
      canvas.drawPath(path, inkStroke(c * .34 - 4, flowColours[k]));
      for (var i = 1; i < cells.length; i++) {
        drawInkLine(
          canvas,
          g.center(cells[i - 1]),
          g.center(cells[i]),
          width: 1.2,
          color: const Color(0x77F3ECDD),
          seed: i,
        );
      }
    }
    for (var k = 0; k < s.pairs.length; k++) {
      for (final cell in s.pairs[k]) {
        final at = g.center(cell);
        drawInked(
          canvas,
          inkCirclePath(at, c * .33, seed: cell, amp: 1),
          flowColours[k],
          width: 2.4,
        );
        drawText(
          canvas,
          '${k + 1}',
          at,
          c * .42,
          color: k == 2 ? Pz.ink : Pz.paper,
        );
        if (hl != null && hl.colour == k)
          canvas.drawPath(inkCirclePath(at, c * .43), inkStroke(3, Pz.brick));
      }
    }
  }
}
