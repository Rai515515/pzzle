import 'dart:math';

import 'package:flutter/widgets.dart';

import '../ui/kit.dart';

/// Shakes its child every time [trigger] changes (invalid move).
class Shaker extends StatelessWidget {
  const Shaker({
    super.key,
    required this.trigger,
    required this.child,
    this.enabled = true,
  });
  final int trigger;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(trigger),
    tween: Tween(begin: trigger == 0 || !enabled ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 300),
    builder: (_, t, c) => Transform.translate(
      offset: Offset(sin(t * pi * 6) * 9 * (1 - t), 0),
      child: c,
    ),
    child: child,
  );
}

/// One gentle swell of the finished board.
class Pulse extends StatelessWidget {
  const Pulse({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: active ? 1 : 0),
    duration: Duration(milliseconds: active ? 400 : 0),
    builder: (_, t, c) =>
        Transform.scale(scale: 1 + .035 * sin(t * pi), child: c),
    child: child,
  );
}

/// Ink blots bursting behind the win card.
class SplashPainter extends CustomPainter {
  const SplashPainter(this.t, this.accent);
  final double t;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final grow = Curves.easeOutCubic.transform(t.clamp(0, 1));
    final r = Random(11);
    for (var i = 0; i < 26; i++) {
      final angle = r.nextDouble() * pi * 2;
      final dist =
          (.35 + r.nextDouble() * .65) * size.shortestSide * .62 * grow;
      final radius = (3 + r.nextDouble() * 17) * grow;
      final colour = i.isEven ? accent : Pz.ink;
      canvas.drawPath(
        inkCirclePath(
          centre + Offset(cos(angle), sin(angle)) * dist,
          radius,
          seed: i,
          amp: radius * .18,
        ),
        inkFill(colour.withValues(alpha: .55)),
      );
    }
  }

  @override
  bool shouldRepaint(SplashPainter old) => old.t != t;
}

/// Paper scraps thrown up from the middle that drift down and fade.
class ConfettiPainter extends CustomPainter {
  const ConfettiPainter(this.t, this.accent);
  final double t;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final colours = [accent, Pz.ochre, Pz.brick, Pz.teal, Pz.sage];
    final r = Random(7);
    for (var i = 0; i < 70; i++) {
      final dx = (r.nextDouble() - .5) * size.width * 1.1;
      final up = (.2 + r.nextDouble() * .5) * size.height;
      final at = Offset(
        size.width / 2 + dx * Curves.easeOutCubic.transform(t),
        size.height * .5 - up * 2.4 * t + up * 3 * t * t,
      );
      final spin = r.nextDouble() * pi + t * (4 + r.nextDouble() * 8);
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(spin);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 10, height: 5),
        inkFill(
          colours[i % colours.length].withValues(
            alpha: ((1 - t) * 3).clamp(0, 1),
          ),
        ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter old) => old.t != t;
}

/// A ring that spreads from [at]; a new [trigger] plays it again.
class TapRing extends StatelessWidget {
  const TapRing({super.key, required this.trigger, required this.at});
  final int trigger;
  final Offset at;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      builder: (_, t, _) => CustomPaint(painter: _RingPainter(t, at)),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.t, this.at);
  final double t;
  final Offset at;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    canvas.drawCircle(
      at,
      10 + 24 * Curves.easeOutCubic.transform(t),
      inkStroke(3 * (1 - t) + .5, Pz.ink.withValues(alpha: .5 * (1 - t))),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.at != at;
}
