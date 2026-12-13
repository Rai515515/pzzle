import 'dart:math';
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// Warm off-white paper with faint fibres and speckle.
class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _PaperPainter(),
    isComplex: true,
    willChange: false,
    child: child,
  );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Pz.paper);
    final r = Random(7);
    final n = (size.width * size.height / 260).round().clamp(0, 6000);
    List<Offset> dots(int count) => [
      for (var i = 0; i < count; i++)
        Offset(r.nextDouble() * size.width, r.nextDouble() * size.height),
    ];
    canvas.drawPoints(
      PointMode.points,
      dots(n),
      Paint()
        ..color = const Color(0x1A6B5A40)
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPoints(
      PointMode.points,
      dots(n ~/ 2),
      Paint()
        ..color = const Color(0x66FFFDF6)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );
    final fibre = Paint()
      ..color = const Color(0x147A6648)
      ..strokeWidth = .8;
    for (var i = 0; i < n ~/ 25; i++) {
      final a = Offset(
        r.nextDouble() * size.width,
        r.nextDouble() * size.height,
      );
      canvas.drawLine(
        a,
        a + Offset(r.nextDouble() * 9 - 4.5, r.nextDouble() * 4 - 2),
        fibre,
      );
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) => false;
}
