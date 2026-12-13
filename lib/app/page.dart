import 'package:material_ui/material_ui.dart';

import '../ui/icons.dart';
import '../ui/kit.dart';
import 'scope.dart';

/// Paper page with a hand-drawn header bar.
class PaperPage extends StatelessWidget {
  const PaperPage({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.back = true,
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  final bool back;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PaperBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
              child: Row(
                children: [
                  if (back)
                    GlyphButton(
                      Glyph.back,
                      'Back',
                      () => Navigator.of(context).maybePop(),
                    )
                  else
                    const SizedBox(width: 8),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Pz.title(30),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

class GlyphButton extends StatelessWidget {
  const GlyphButton(
    this.glyph,
    this.label,
    this.onTap, {
    super.key,
    this.badge,
  });
  final Glyph glyph;
  final String label;
  final VoidCallback? onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: badge == null ? label : '$label, $badge',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: PressFeedback.wrap(context, onTap),
      child: Opacity(
        opacity: onTap == null ? .3 : 1,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(26, 26),
                painter: GlyphPainter(glyph),
              ),
              if (badge != null)
                Positioned(
                  right: 3,
                  top: 1,
                  child: Text(badge!, style: Pz.title(17, Pz.brick)),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

Route<T> paperRoute<T>(BuildContext context, Widget page) {
  final still = reducedMotionOf(context);
  return PageRouteBuilder<T>(
    transitionDuration: Duration(milliseconds: still ? 0 : 280),
    reverseTransitionDuration: Duration(milliseconds: still ? 0 : 200),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, a, _, child) {
      final t = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: t,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(.06, 0),
            end: Offset.zero,
          ).animate(t),
          child: child,
        ),
      );
    },
  );
}
