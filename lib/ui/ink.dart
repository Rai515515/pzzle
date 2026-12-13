import 'dart:math';

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Deterministic wobble so outlines look drawn by hand but never shimmer.
double wobble(int seed, int i, double amp) {
  final v = sin(seed * 12.9898 + i * 78.233) * 43758.5453;
  return (v - v.floorToDouble() - 0.5) * 2 * amp;
}

Path inkLinePath(Offset a, Offset b, {int seed = 1, double amp = 1.4}) {
  final d = b - a;
  final len = d.distance;
  final path = Path()..moveTo(a.dx, a.dy);
  if (len == 0) return path;
  final n = Offset(-d.dy / len, d.dx / len);
  final steps = max(2, (len / 34).ceil());
  for (var i = 1; i <= steps; i++) {
    final mid = a + d * ((i - 0.5) / steps) + n * wobble(seed, i, amp);
    final end = i == steps
        ? b
        : a + d * (i / steps) + n * wobble(seed, i + 50, amp * .5);
    path.quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);
  }
  return path;
}

/// Closed hand-drawn polygon.
Path inkPolyPath(List<Offset> points, {int seed = 1, double amp = 1.4}) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);
  for (var i = 0; i < points.length; i++) {
    final a = points[i];
    final b = points[(i + 1) % points.length];
    final d = b - a;
    final len = max(d.distance, .001);
    final mid =
        (a + b) / 2 + Offset(-d.dy / len, d.dx / len) * wobble(seed, i, amp);
    path.quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
  }
  return path..close();
}

Path inkRectPath(Rect r, {int seed = 1, double amp = 1.4, double radius = 6}) {
  final c = min(radius, r.shortestSide / 2);
  return inkPolyPath(
    [
      Offset(r.left + c, r.top),
      Offset(r.right - c, r.top),
      Offset(r.right, r.top + c),
      Offset(r.right, r.bottom - c),
      Offset(r.right - c, r.bottom),
      Offset(r.left + c, r.bottom),
      Offset(r.left, r.bottom - c),
      Offset(r.left, r.top + c),
    ],
    seed: seed,
    amp: amp,
  );
}

Path inkCirclePath(
  Offset centre,
  double radius, {
  int seed = 1,
  double amp = 1,
}) {
  const n = 9;
  Offset at(double i) {
    final a = i / n * 2 * pi;
    final r = radius + wobble(seed, (i * 2).round() % (n * 2), amp);
    return centre + Offset(cos(a), sin(a)) * r;
  }

  final path = Path()..moveTo(at(0).dx, at(0).dy);
  for (var i = 0; i < n; i++) {
    final ctrl = centre + (at(i + .5) - centre) * (1 / cos(pi / n));
    path.quadraticBezierTo(ctrl.dx, ctrl.dy, at(i + 1.0).dx, at(i + 1.0).dy);
  }
  return path..close();
}

Paint inkStroke([double width = 2, Color color = Pz.ink]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = color;

Paint inkFill(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.fill;

/// Flat gouache fill plus a slightly uneven outline.
void drawInked(
  Canvas c,
  Path path,
  Color fill, {
  double width = 2,
  Color line = Pz.ink,
}) {
  c.drawPath(path, inkFill(fill));
  c.drawPath(path, inkStroke(width, line));
}

void drawInkLine(
  Canvas c,
  Offset a,
  Offset b, {
  double width = 2,
  Color color = Pz.ink,
  int seed = 1,
}) => c.drawPath(inkLinePath(a, b, seed: seed), inkStroke(width, color));

/// Pencil hatching inside [clip]; used so state never relies on colour alone.
void drawHatch(
  Canvas c,
  Rect clip, {
  double gap = 7,
  Color color = Pz.ink,
  double width = 1,
  bool cross = false,
}) {
  c.save();
  c.clipRect(clip);
  final paint = inkStroke(width, color);
  for (var x = clip.left - clip.height; x < clip.right; x += gap) {
    c.drawLine(
      Offset(x, clip.bottom),
      Offset(x + clip.height, clip.top),
      paint,
    );
    if (cross)
      c.drawLine(
        Offset(x, clip.top),
        Offset(x + clip.height, clip.bottom),
        paint,
      );
  }
  c.restore();
}

/// Centred text on a canvas in the hand-lettered font.
void drawText(
  Canvas c,
  String text,
  Offset centre,
  double size, {
  Color color = Pz.ink,
  String font = Pz.display,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: font,
        fontSize: size,
        color: color,
        height: 1,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, centre - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

Path starPath(Offset centre, double r, {int seed = 3}) => inkPolyPath(
  [
    for (var i = 0; i < 10; i++)
      centre +
          Offset(cos(-pi / 2 + i * pi / 5), sin(-pi / 2 + i * pi / 5)) *
              (i.isEven ? r : r * .48),
  ],
  seed: seed,
  amp: r * .05,
);
