import 'dart:math';

import 'package:flutter/widgets.dart';

import 'ink.dart';
import 'theme.dart';

enum Glyph { back, undo, redo, reset, hint, help, settings, check, lock, play }

/// Small inked glyphs used instead of stock icons.
class GlyphPainter extends CustomPainter {
  const GlyphPainter(this.glyph, [this.color = Pz.ink]);
  final Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final pen = inkStroke(s * .11, color);
    void line(List<Offset> pts) {
      for (var i = 0; i + 1 < pts.length; i++) {
        canvas.drawPath(
          inkLinePath(pts[i], pts[i + 1], seed: i + glyph.index, amp: s * .02),
          pen,
        );
      }
    }

    switch (glyph) {
      case Glyph.back:
        line([p(.62, .16), p(.26, .5), p(.62, .84)]);
      case Glyph.undo || Glyph.redo:
        if (glyph == Glyph.redo) {
          canvas.translate(s, 0);
          canvas.scale(-1, 1);
        }
        canvas.drawPath(
          Path()
            ..moveTo(s * .2, s * .42)
            ..cubicTo(s * .55, s * .05, s, s * .45, s * .72, s * .82),
          pen,
        );
        line([p(.18, .14), p(.2, .43), p(.5, .47)]);
      case Glyph.reset:
        canvas.drawArc(
          Rect.fromCircle(center: p(.5, .52), radius: s * .34),
          -pi * .35,
          pi * 1.7,
          false,
          pen,
        );
        line([p(.52, .1), p(.74, .22), p(.6, .4)]);
      case Glyph.hint:
        canvas.drawPath(inkCirclePath(p(.5, .4), s * .26, amp: s * .02), pen);
        line([p(.4, .72), p(.6, .72)]);
        line([p(.43, .88), p(.57, .88)]);
      case Glyph.help:
        canvas.drawPath(
          Path()
            ..moveTo(s * .3, s * .32)
            ..cubicTo(s * .34, s * .02, s * .86, s * .12, s * .66, s * .42)
            ..quadraticBezierTo(s * .5, s * .52, s * .5, s * .66),
          pen,
        );
        canvas.drawCircle(p(.5, .86), s * .07, inkFill(color));
      case Glyph.settings:
        for (var i = 0; i < 3; i++) {
          final y = .22 + i * .28;
          line([p(.12, y), p(.88, y)]);
          canvas.drawCircle(p(i == 1 ? .66 : .34, y), s * .1, inkFill(color));
        }
      case Glyph.check:
        line([p(.14, .55), p(.4, .8), p(.86, .22)]);
      case Glyph.lock:
        canvas.drawPath(
          inkRectPath(
            Rect.fromLTRB(s * .22, s * .46, s * .78, s * .88),
            amp: s * .02,
          ),
          pen,
        );
        canvas.drawArc(
          Rect.fromLTRB(s * .32, s * .14, s * .68, s * .72),
          pi,
          pi,
          false,
          pen,
        );
      case Glyph.play:
        drawInked(
          canvas,
          inkPolyPath([p(.26, .14), p(.86, .5), p(.26, .86)], amp: s * .03),
          color,
          width: s * .08,
          line: color,
        );
    }
  }

  @override
  bool shouldRepaint(GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
