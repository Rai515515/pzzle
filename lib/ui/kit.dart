import 'package:flutter/widgets.dart';

import 'ink.dart';
import 'theme.dart';

export 'ink.dart';
export 'paper.dart';
export 'theme.dart';

/// Lets the app add a click to every button below it.
class PressFeedback extends InheritedWidget {
  const PressFeedback({
    super.key,
    required this.onPress,
    required super.child,
  });
  final VoidCallback onPress;

  static VoidCallback? wrap(BuildContext context, VoidCallback? onTap) {
    final press = context
        .getInheritedWidgetOfExactType<PressFeedback>()
        ?.onPress;
    if (onTap == null || press == null) return onTap;
    return () {
      press();
      onTap();
    };
  }

  @override
  bool updateShouldNotify(PressFeedback old) => false;
}

class InkBoxPainter extends CustomPainter {
  const InkBoxPainter({
    this.fill = Pz.paper,
    this.seed = 1,
    this.width = 2,
    this.shadow = true,
    this.line = Pz.ink,
  });
  final Color fill;
  final Color line;
  final int seed;
  final double width;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final path = inkRectPath(Offset.zero & size, seed: seed, radius: 10);
    if (shadow)
      canvas.drawPath(
        path.shift(const Offset(2.5, 3.5)),
        inkFill(const Color(0x332B2622)),
      );
    drawInked(canvas, path, fill, width: width, line: line);
  }

  @override
  bool shouldRepaint(InkBoxPainter old) =>
      old.fill != fill ||
      old.seed != seed ||
      old.width != width ||
      old.shadow != shadow ||
      old.line != line;
}

class InkCard extends StatelessWidget {
  const InkCard({
    super.key,
    required this.child,
    this.fill = Pz.paper,
    this.seed = 1,
    this.padding = const EdgeInsets.all(12),
  });
  final Widget child;
  final Color fill;
  final int seed;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: InkBoxPainter(fill: fill, seed: seed),
    child: Padding(padding: padding, child: child),
  );
}

/// A pressable hand-drawn button, at least 48dp tall.
class InkButton extends StatefulWidget {
  const InkButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.fill = Pz.paper,
    this.seed = 2,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onTap;
  final CustomPainter? icon;
  final Color fill;
  final int seed;
  final bool compact;

  @override
  State<InkButton> createState() => _InkButtonState();
}

class _InkButtonState extends State<InkButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final light = widget.fill.computeLuminance() > .35;
    final ink = light ? Pz.ink : Pz.paper;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: PressFeedback.wrap(context, widget.onTap),
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: () => setState(() => _down = false),
        child: Opacity(
          opacity: enabled ? 1 : .4,
          child: Transform.translate(
            offset: _down ? const Offset(1.5, 2) : Offset.zero,
            child: CustomPaint(
              painter: InkBoxPainter(
                fill: widget.fill,
                seed: widget.seed,
                shadow: !_down,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: 48,
                  minWidth: widget.compact ? 56 : 120,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null)
                        CustomPaint(
                          size: const Size(22, 22),
                          painter: widget.icon,
                        ),
                      if (widget.icon != null && !widget.compact)
                        const SizedBox(width: 8),
                      if (!widget.compact || widget.icon == null)
                        Flexible(
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: Pz.title(20, ink),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Up to three stars; earned ones are stamped in ochre, the rest outlined.
class StarRow extends StatelessWidget {
  const StarRow(this.earned, {super.key, this.size = 18, this.progress = 1});
  final int earned;
  final double size;
  final double progress;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$earned of 3 stars',
    child: CustomPaint(
      size: Size(size * 3.4, size * 1.1),
      painter: _StarsPainter(earned, progress),
    ),
  );
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter(this.earned, this.progress);
  final int earned;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    for (var i = 0; i < 3; i++) {
      final centre = Offset(size.width * (i + .5) / 3, r);
      canvas.drawPath(
        starPath(centre, r, seed: i),
        inkStroke(r * .12, Pz.inkSoft),
      );
      final t = (progress * 3 - i).clamp(0.0, 1.0);
      if (i < earned && t > 0) {
        drawInked(
          canvas,
          starPath(centre, r * (1.6 - .6 * t), seed: i + 9),
          Pz.ochre.withValues(alpha: t),
          width: r * .12,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) =>
      old.earned != earned || old.progress != progress;
}
