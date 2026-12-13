import 'package:flutter/widgets.dart';

import 'ink.dart';
import 'theme.dart';

/// The app mark: a hand-inked "P" on a puzzle piece.
class LogoPainter extends CustomPainter {
  const LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final piece = Path()..moveTo(12 * s, 22 * s);
    void to(double x, double y) => piece.lineTo(x * s, y * s);
    void curve(double a, double b, double c, double d, double e, double f) =>
        piece.cubicTo(a * s, b * s, c * s, d * s, e * s, f * s);
    to(38, 21);
    curve(46, 20, 34, 6, 49, 5);
    curve(64, 6, 52, 20, 60, 21);
    to(82, 22);
    to(81, 46);
    curve(82, 54, 96, 42, 96, 57);
    curve(95, 72, 82, 60, 81, 68);
    to(80, 92);
    to(46, 91);
    to(11, 92);
    piece.close();
    canvas.drawPath(piece.shift(p(3, 4)), inkFill(const Color(0x402B2622)));
    drawInked(canvas, piece, Pz.teal, width: 3.4 * s);
    final pen = inkStroke(9 * s, Pz.paper);
    canvas.drawPath(inkLinePath(p(34, 36), p(35, 80), seed: 4, amp: s), pen);
    canvas.drawPath(
      Path()
        ..moveTo(33 * s, 37 * s)
        ..cubicTo(72 * s, 29 * s, 74 * s, 63 * s, 36 * s, 60 * s),
      pen,
    );
  }

  @override
  bool shouldRepaint(LogoPainter old) => false;
}
