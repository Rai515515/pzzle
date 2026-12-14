import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Jugs on a shelf, with the tap and sink below when there are any.
class JugLayout {
  JugLayout(Size size, JugState s) {
    final slot = size.width / s.caps.length;
    final shelf = size.height - 100;
    final biggest = s.caps.reduce(max);
    jugs = [
      for (var i = 0; i < s.caps.length; i++)
        () {
          final h = (shelf - 60) * (.35 + .65 * s.caps[i] / biggest);
          return Rect.fromLTWH(slot * i + 10, shelf - h, slot - 20, h);
        }(),
    ];
    tapKey = Rect.fromLTWH(size.width / 2 - 118, size.height - 70, 110, 52);
    sinkKey = Rect.fromLTWH(size.width / 2 + 8, size.height - 70, 110, 52);
  }
  late final List<Rect> jugs;
  late final Rect tapKey;
  late final Rect sinkKey;

  Offset source(int i) => i < 0 ? tapKey.center : jugs[i].center;
  Offset target(int i) => i < 0 ? sinkKey.center : jugs[i].center;
}

class JugBoard extends StatefulWidget {
  const JugBoard(this.args, {super.key});
  final BoardArgs<JugState, PourMove> args;

  @override
  State<JugBoard> createState() => _JugBoardState();
}

class _JugBoardState extends State<JugBoard> {
  /// The chosen source: a jug, -1 for the tap, null for nothing.
  int? _from;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = JugLayout(box.biggest, s);
      return Ease<JugState>(
        state: s,
        still: widget.args.reducedMotion,
        builder: (from, t) => Touch(
          label:
              'Measure ${s.goal}. ${[for (var i = 0; i < s.caps.length; i++) '${s.fill[i]} of ${s.caps[i]}'].join(', ')}',
          onTap: (p) => _tap(l, s, p),
          painter: Draw((canvas, size) => _paint(canvas, size, l, s, from, t)),
        ),
      );
    },
  );

  void _tap(JugLayout l, JugState s, Offset p) {
    int? hit;
    for (var i = 0; i < l.jugs.length; i++) {
      if (l.jugs[i].inflate(8).contains(p)) hit = i;
    }
    final from = _from;
    if (from == null) {
      if (s.tap && l.tapKey.contains(p)) hit = -1;
      if (hit != null) setState(() => _from = hit);
      return;
    }
    if (s.tap && l.sinkKey.contains(p)) hit = -1;
    setState(() => _from = null);
    if (hit != null && hit != from) widget.args.play((from: from, to: hit));
  }

  void _paint(
    Canvas canvas,
    Size size,
    JugLayout l,
    JugState s,
    JugState? before,
    double t,
  ) {
    drawText(canvas, 'Measure ${s.goal}', Offset(size.width / 2, 22), 26);
    for (var i = 0; i < l.jugs.length; i++) {
      final r = l.jugs[i];
      final was = (before?.fill[i] ?? s.fill[i]).toDouble();
      final level = was + (s.fill[i] - was) * t;
      drawInked(
        canvas,
        inkRectPath(r, seed: i, radius: 10),
        _from == i ? const Color(0xFFF7E3B0) : Pz.paper,
        width: _from == i ? 4 : 2.5,
      );
      if (level > 0) {
        final h = r.height * level / s.caps[i];
        drawInked(
          canvas,
          inkRectPath(
            Rect.fromLTRB(r.left + 4, r.bottom - h, r.right - 4, r.bottom - 3),
            seed: i + 7,
            radius: 6,
          ),
          const Color(0xFF8FB7C9),
          width: 1.4,
        );
      }
      drawText(canvas, '${s.fill[i]}', r.center, 34);
      drawText(
        canvas,
        'holds ${s.caps[i]}',
        Offset(r.center.dx, r.bottom + 16),
        17,
      );
    }
    if (s.tap) {
      for (final (key, label, on) in [
        (l.tapKey, 'Tap', _from == -1),
        (l.sinkKey, 'Sink', false),
      ]) {
        drawInked(
          canvas,
          inkRectPath(key, seed: 31, radius: 10),
          on ? Pz.ochre : Pz.paperDeep,
        );
        drawText(canvas, label, key.center, 22);
      }
    }
    final hl = widget.args.highlight;
    if (hl != null) {
      final a = hl.from < 0 ? l.tapKey : l.jugs[hl.from];
      final b = hl.to < 0 ? l.sinkKey : l.jugs[hl.to];
      drawHighlight(canvas, a);
      drawHighlight(canvas, b);
      drawText(
        canvas,
        '1',
        Offset(a.center.dx, a.top + 14),
        20,
        color: Pz.brick,
      );
      drawText(
        canvas,
        '2',
        Offset(b.center.dx, b.top + 14),
        20,
        color: Pz.brick,
      );
    }
  }
}
