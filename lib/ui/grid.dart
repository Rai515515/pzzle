import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'ink.dart';

/// Geometry of a cols x rows grid centred in a box.
class GridGeom {
  GridGeom(
    Size size,
    this.cols,
    this.rows, {
    double margin = 6,
    double top = 0,
    double bottom = 0,
  }) {
    final h = size.height - top - bottom;
    cell = max(
      4,
      min((size.width - margin * 2) / cols, (h - margin * 2) / rows),
    );
    origin = Offset(
      (size.width - cell * cols) / 2,
      top + (h - cell * rows) / 2,
    );
  }
  final int cols;
  final int rows;

  /// Boards with clue margins reposition the grid after construction.
  late double cell;
  late Offset origin;

  Rect get bounds => origin & Size(cell * cols, cell * rows);
  Rect rect(int i) =>
      origin + Offset((i % cols) * cell, (i ~/ cols) * cell) &
      Size.square(cell);
  Offset center(int i) => rect(i).center;
  int? indexAt(Offset p) {
    final x = ((p.dx - origin.dx) / cell).floor();
    final y = ((p.dy - origin.dy) / cell).floor();
    return x < 0 || y < 0 || x >= cols || y >= rows ? null : y * cols + x;
  }
}

/// A painter defined by a closure. Boards are small, so always repaint.
class Draw extends CustomPainter {
  const Draw(this.draw);
  final void Function(Canvas canvas, Size size) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(Draw old) => true;
}

/// Header art drawn on a fixed 200 x 120 sheet and scaled to fit.
class Vignette extends StatelessWidget {
  const Vignette(this.draw, {super.key});
  final void Function(Canvas canvas) draw;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: Draw((canvas, size) {
      final k = min(size.width / 200, size.height / 120);
      canvas.translate((size.width - 200 * k) / 2, (size.height - 120 * k) / 2);
      canvas.scale(k);
      draw(canvas);
    }),
  );
}

/// Tap and drag input over a painted board.
class Touch extends StatelessWidget {
  const Touch({
    super.key,
    required this.painter,
    this.onTap,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
    this.label,
  });
  final CustomPainter painter;
  final void Function(Offset p)? onTap;
  final void Function(Offset p)? onDragStart;
  final void Function(Offset p)? onDragUpdate;
  final VoidCallback? onDragEnd;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final drags = onDragStart != null;
    return Semantics(
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Report where the finger landed, not where the drag was recognised.
        dragStartBehavior: DragStartBehavior.down,
        onTapUp: onTap == null ? null : (d) => onTap!(d.localPosition),
        onPanStart: drags ? (d) => onDragStart!(d.localPosition) : null,
        onPanUpdate: drags ? (d) => onDragUpdate?.call(d.localPosition) : null,
        onPanEnd: drags ? (_) => onDragEnd?.call() : null,
        child: CustomPaint(size: Size.infinite, painter: painter),
      ),
    );
  }
}

/// The ringed marker used to show a hinted or tutorial target.
void drawHighlight(
  Canvas canvas,
  Rect r, {
  Color color = const Color(0xFFB5523B),
}) {
  canvas.drawRect(r.deflate(2), inkFill(color.withValues(alpha: .22)));
  canvas.drawPath(
    inkRectPath(r.deflate(1), seed: 41, radius: r.shortestSide * .2),
    inkStroke(max(3, r.shortestSide * .08), color),
  );
}

/// Rebuilds with t running 0 to 1 after each new [state], so a board can
/// slide its pieces from where they were in `from` to where they are now.
class Ease<S> extends StatefulWidget {
  const Ease({
    super.key,
    required this.state,
    required this.still,
    required this.builder,
  });
  final S state;
  final bool still;
  final Widget Function(S? from, double t) builder;

  @override
  State<Ease<S>> createState() => _EaseState<S>();
}

class _EaseState<S> extends State<Ease<S>> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: 1,
  );
  S? _from;

  @override
  void didUpdateWidget(Ease<S> old) {
    super.didUpdateWidget(old);
    if (identical(old.state, widget.state)) return;
    _from = old.state;
    if (widget.still) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) =>
        widget.builder(_from, Curves.easeOutCubic.transform(_c.value)),
  );
}
