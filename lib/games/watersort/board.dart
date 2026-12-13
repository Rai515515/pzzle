import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Up to two rows of tubes on a slate shelf.
class TubeLayout {
  TubeLayout(this.size, this.count) {
    rows = count > 5 ? 2 : 1;
    perRow = (count / rows).ceil();
    slot = min(78.0, size.width / perRow);
    height = min(250.0, size.height / rows - 34);
  }
  final Size size;
  final int count;
  late final int rows;
  late final int perRow;
  late final double slot;
  late final double height;

  Rect tube(int i) {
    final row = i ~/ perRow;
    final inRow = row == rows - 1 ? count - perRow * (rows - 1) : perRow;
    final left = (size.width - inRow * slot) / 2 + (i % perRow) * slot;
    final top =
        (size.height - rows * (height + 30)) / 2 + row * (height + 30) + 24;
    return Rect.fromLTWH(left + slot * .12, top, slot * .76, height);
  }

  int? at(Offset p) {
    for (var i = 0; i < count; i++) {
      if (tube(i).inflate(slot * .12).contains(p)) return i;
    }
    return null;
  }
}

const liquidColours = [
  Pz.brick,
  Pz.ochre,
  Pz.sage,
  Pz.indigo,
  Pz.plum,
  Pz.teal,
];

/// A shape per colour, so the liquids differ without colour.
void drawLiquidMark(Canvas canvas, int colour, Offset c, double r) {
  final pen = inkStroke(2, Pz.paper);
  switch (colour) {
    case 0:
      canvas.drawCircle(c, r, pen);
    case 1:
      canvas.drawLine(c - Offset(r, 0), c + Offset(r, 0), pen);
      canvas.drawLine(c - Offset(0, r), c + Offset(0, r), pen);
    case 2:
      canvas.drawPath(
        inkPolyPath([
          c + Offset(0, -r),
          c + Offset(r, r),
          c + Offset(-r, r),
        ], amp: .4),
        pen,
      );
    case 3:
      canvas.drawRect(Rect.fromCircle(center: c, radius: r * .8), pen);
    case 4:
      canvas.drawLine(c - Offset(r, r), c + Offset(r, r), pen);
      canvas.drawLine(c + Offset(-r, r), c + Offset(r, -r), pen);
    default:
      canvas.drawLine(c - Offset(r, r * .5), c + Offset(r, -r * .5), pen);
      canvas.drawLine(c - Offset(r, -r * .5), c + Offset(r, r * .5), pen);
  }
}

class WaterBoard extends StatefulWidget {
  const WaterBoard(this.args, {super.key});
  final BoardArgs<WaterState, Pour> args;

  @override
  State<WaterBoard> createState() => _WaterBoardState();
}

class _WaterBoardState extends State<WaterBoard> {
  int? _from;

  void _tap(int? i) {
    if (i == null) return;
    final from = _from;
    if (from == null) {
      if (widget.args.state.tubes[i].isNotEmpty) setState(() => _from = i);
      return;
    }
    setState(() => _from = null);
    if (from != i) widget.args.play((from: from, to: i));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final layout = TubeLayout(box.biggest, s.tubes.length);
      return Ease<WaterState>(
        state: s,
        still: widget.args.reducedMotion,
        builder: (from, t) => Touch(
        label: 'Tubes: ${s.tubes.join(', ')}',
        onTap: (p) => _tap(layout.at(p)),
        painter: Draw((canvas, size) {
          final hl = widget.args.highlight;
          for (var i = 0; i < s.tubes.length; i++) {
            var r = layout.tube(i);
            if (i == _from) r = r.shift(const Offset(0, -18));
            _paintTube(canvas, s, i, r, from, t);
            if (hl != null && (i == hl.from || i == hl.to)) {
              drawHighlight(canvas, r.inflate(4));
              drawText(
                canvas,
                i == hl.from ? '1' : '2',
                Offset(r.center.dx, r.top - 14),
                22,
                color: Pz.brick,
              );
            }
          }
        }),
        ),
      );
    },
  );

  void _paintTube(
    Canvas canvas,
    WaterState s,
    int i,
    Rect r,
    WaterState? from,
    double t,
  ) {
    // Shorter tubes keep the same segment height.
    final seg = (r.height - 14) / s.size;
    final body = Rect.fromLTRB(
      r.left,
      r.bottom - seg * s.caps[i] - 14,
      r.right,
      r.bottom,
    );
    final glass = Path()
      ..moveTo(body.left, body.top)
      ..lineTo(body.left, body.bottom - body.width / 2)
      ..arcToPoint(
        Offset(body.right, body.bottom - body.width / 2),
        radius: Radius.circular(body.width / 2),
        clockwise: false,
      )
      ..lineTo(body.right, body.top);
    drawInkLine(
      canvas,
      Offset(r.left - 6, r.bottom + 6),
      Offset(r.right + 6, r.bottom + 6),
      width: 4,
      color: const Color(0xFF6B5847),
      seed: i,
    );
    canvas.drawPath(glass, inkFill(const Color(0x33FFFFFF)));
    canvas.save();
    canvas.clipPath(glass);
    final now = s.tubes[i];
    final was = t < 1 ? from?.tubes[i] ?? now : now;
    for (var k = 0; k < max(now.length, was.length); k++) {
      final colour = (k < now.length ? now : was).codeUnitAt(k) - 65;
      // Bands arriving grow from nothing; bands leaving shrink to nothing.
      final full = k >= now.length ? 1 - t : (k >= was.length ? t : 1.0);
      final band = Rect.fromLTWH(
        body.left,
        body.bottom - (k + full) * seg,
        body.width,
        seg * full + .5,
      );
      canvas.drawRect(band, inkFill(liquidColours[colour]));
      drawInkLine(
        canvas,
        band.topLeft,
        band.topRight,
        width: 1.4,
        seed: i * 7 + k,
      );
      if (full > .6)
        drawLiquidMark(
          canvas,
          colour,
          band.center,
          min(seg, body.width) * .17,
        );
    }
    canvas.restore();
    canvas.drawPath(glass, inkStroke(2.6));
    drawInkLine(
      canvas,
      Offset(body.left - 4, body.top),
      Offset(body.right + 4, body.top),
      width: 3,
      seed: i + 3,
    );
    drawInkLine(
      canvas,
      Offset(body.left + 6, body.top + 10),
      Offset(body.left + 6, body.top + body.height * .4),
      width: 2,
      color: const Color(0x99FFFFFF),
      seed: i,
    );
  }
}
