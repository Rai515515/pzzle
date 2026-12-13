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
