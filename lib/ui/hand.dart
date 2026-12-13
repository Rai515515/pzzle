import 'package:flutter/widgets.dart';

import 'ink.dart';
import 'theme.dart';

/// The tutorial hand: it glides to a tap point or drags along a path.
class HandOverlay extends StatefulWidget {
  const HandOverlay({
    super.key,
    required this.path,
    this.reducedMotion = false,
  });
  final List<Offset> path;
  final bool reducedMotion;

  @override
  State<HandOverlay> createState() => _HandOverlayState();
}

class _HandOverlayState extends State<HandOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.reducedMotion) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) => CustomPaint(
        size: Size.infinite,
        painter: _HandPainter(
          widget.path,
          widget.reducedMotion ? .5 : _c.value,
        ),
      ),
    ),
  );
}

class _HandPainter extends CustomPainter {
  const _HandPainter(this.path, this.t);
  final List<Offset> path;
  final double t;

  Offset _along(double f) {
    final lengths = [
      for (var i = 1; i < path.length; i++) (path[i] - path[i - 1]).distance,
    ];
    var left = lengths.fold<double>(0, (a, b) => a + b) * f;
    for (var i = 0; i < lengths.length; i++) {
      if (left <= lengths[i] && lengths[i] > 0)
        return Offset.lerp(path[i], path[i + 1], left / lengths[i])!;
      left -= lengths[i];
    }
    return path.last;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (path.isEmpty) return;
    final drag = path.length > 1;
    var tip = path.first;
    var press = false;
    if (drag) {
      final f = ((t - .2) / .6).clamp(0.0, 1.0);
      tip = _along(Curves.easeInOut.transform(f));
      press = t > .15 && t < .85;
      if (press) {
        final trail = Path()..moveTo(path.first.dx, path.first.dy);
        for (var i = 1; i <= 24; i++) {
          final q = _along(Curves.easeInOut.transform(f) * i / 24);
          trail.lineTo(q.dx, q.dy);
        }
        canvas.drawPath(trail, inkStroke(5, const Color(0x55B5523B)));
      }
    } else {
      press = t > .45 && t < .75;
      tip += press ? Offset.zero : const Offset(6, 10);
    }
    if (press) canvas.drawPath(inkCirclePath(tip, 17), inkStroke(3, Pz.brick));
    // Index finger ending at the tip, then the palm below and to the right.
    Offset p(double x, double y) => tip + Offset(x, y);
    final hand = Path()
      ..moveTo(p(-6, 2).dx, p(-6, 2).dy)
      ..quadraticBezierTo(p(-2, -8).dx, p(-2, -8).dy, p(7, 0).dx, p(7, 0).dy)
      ..lineTo(p(14, 22).dx, p(14, 22).dy)
      ..quadraticBezierTo(
        p(22, 17).dx,
        p(22, 17).dy,
        p(26, 25).dx,
        p(26, 25).dy,
      )
      ..quadraticBezierTo(
        p(35, 22).dx,
        p(35, 22).dy,
        p(38, 31).dx,
        p(38, 31).dy,
      )
      ..quadraticBezierTo(
        p(47, 46).dx,
        p(47, 46).dy,
        p(36, 66).dx,
        p(36, 66).dy,
      )
      ..lineTo(p(14, 70).dx, p(14, 70).dy)
      ..quadraticBezierTo(
        p(4, 56).dx,
        p(4, 56).dy,
        p(-10, 42).dx,
        p(-10, 42).dy,
      )
      ..quadraticBezierTo(
        p(-12, 32).dx,
        p(-12, 32).dy,
        p(3, 37).dx,
        p(3, 37).dy,
      )
      ..close();
    canvas.drawPath(
      hand.shift(const Offset(3, 4)),
      inkFill(const Color(0x402B2622)),
    );
    drawInked(canvas, hand, const Color(0xFFF1CBA5), width: 2.4);
    drawInkLine(canvas, p(14, 24), p(15, 34), width: 1.6, seed: 4);
    drawInkLine(canvas, p(26, 27), p(26, 36), width: 1.6, seed: 5);
  }

  @override
  bool shouldRepaint(_HandPainter old) => old.t != t || old.path != path;
}
