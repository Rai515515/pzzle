import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

/// Far bank on top, the river in the middle, the near bank and Go below.
class RiverLayout {
  RiverLayout(Size size, RiverState s) {
    final n = s.kinds.length;
    final perRow = n <= 4 ? n : 3;
    final bank = size.height * .3;
    radius = min(
      32.0,
      min(size.width / perRow, bank / ((n + perRow - 1) ~/ perRow)) * .4,
    );
    Offset spot(int i, double top) {
      final rows = (n + perRow - 1) ~/ perRow;
      return Offset(
        size.width / perRow * (i % perRow + .5),
        top + bank / rows * (i ~/ perRow + .5),
      );
    }

    farBank = Rect.fromLTWH(6, 4, size.width - 12, bank);
    nearBank = Rect.fromLTWH(6, size.height - bank - 62, size.width - 12, bank);
    farSpots = [for (var i = 0; i < n; i++) spot(i, farBank.top)];
    nearSpots = [for (var i = 0; i < n; i++) spot(i, nearBank.top)];
    final water = (farBank.bottom + nearBank.top) / 2;
    hull = Rect.fromCenter(
      center: Offset(size.width / 2, water),
      width: min(size.width - 40, 250),
      height: radius * 2 + 22,
    );
    goKey = Rect.fromLTWH(size.width / 2 - 60, size.height - 54, 120, 50);
  }
  late final double radius;
  late final Rect farBank;
  late final Rect nearBank;
  late final Rect hull;
  late final Rect goKey;
  late final List<Offset> farSpots;
  late final List<Offset> nearSpots;

  Offset seat(int i, int of) => Offset(
    hull.center.dx + (i - (of - 1) / 2) * radius * 2.3,
    hull.center.dy,
  );
}

class RiverBoard extends StatefulWidget {
  const RiverBoard(this.args, {super.key});
  final BoardArgs<RiverState, int> args;

  @override
  State<RiverBoard> createState() => _RiverBoardState();
}

class _RiverBoardState extends State<RiverBoard> {
  int _boat = 0;

  List<int> _seated(int group) => [
    for (var i = 0; i < widget.args.state.kinds.length; i++)
      if (group >> i & 1 == 1) i,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final l = RiverLayout(box.biggest, s);
      final aboard = (widget.args.highlight ?? _boat) & s.here;
      return Touch(
        label:
            'Near bank: ${_names(s, s.everyone & ~s.across)}. Far bank: ${_names(s, s.across)}.',
        onTap: (p) => _tap(l, s, aboard, p),
        painter: Draw((canvas, size) => _paint(canvas, l, s, aboard)),
      );
    },
  );

  String _names(RiverState s, int group) =>
      [for (final i in _seated(group)) s.names[i]].join(', ');

  void _tap(RiverLayout l, RiverState s, int aboard, Offset p) {
    if (l.goKey.contains(p)) {
      if (widget.args.play(aboard)) setState(() => _boat = 0);
      return;
    }
    final seated = _seated(aboard);
    for (var i = 0; i < seated.length; i++) {
      if ((l.seat(i, seated.length) - p).distance <= l.radius * 1.15) {
        setState(() => _boat = aboard & ~(1 << seated[i]));
        return;
      }
    }
    final spots = s.far ? l.farSpots : l.nearSpots;
    for (var i = 0; i < s.kinds.length; i++) {
      if (s.here >> i & 1 == 1 &&
          aboard >> i & 1 == 0 &&
          (spots[i] - p).distance <= l.radius * 1.25 &&
          seated.length < s.boat) {
        setState(() => _boat = aboard | 1 << i);
        return;
      }
    }
  }

  void _paint(Canvas canvas, RiverLayout l, RiverState s, int aboard) {
    drawInked(
      canvas,
      inkRectPath(
        Rect.fromLTRB(0, l.farBank.bottom, l.farBank.right + 6, l.nearBank.top),
        seed: 5,
        radius: 2,
      ),
      const Color(0xFFBCD3DC),
      width: 1.4,
    );
    for (final (bank, seed) in [(l.farBank, 81), (l.nearBank, 82)]) {
      drawInked(
        canvas,
        inkRectPath(bank, seed: seed, radius: 12),
        const Color(0xFFD9DEC0),
      );
    }
    drawInked(
      canvas,
      inkRectPath(
        l.hull.shift(Offset(0, s.far ? -14 : 14)),
        seed: 83,
        radius: 30,
      ),
      const Color(0xFFC79A64),
      width: 2.6,
    );
    for (var i = 0; i < s.kinds.length; i++) {
      if (aboard >> i & 1 == 1) continue;
      _token(
        canvas,
        l,
        s,
        i,
        s.across >> i & 1 == 1 ? l.farSpots[i] : l.nearSpots[i],
      );
    }
    final seated = _seated(aboard);
    for (var i = 0; i < seated.length; i++) {
      final at = l.seat(i, seated.length) + Offset(0, s.far ? -14 : 14);
      _token(canvas, l, s, seated[i], at);
      if (widget.args.highlight != null) {
        canvas.drawPath(
          inkCirclePath(at, l.radius * 1.12, seed: i),
          inkStroke(3, Pz.brick),
        );
      }
    }
    drawInked(
      canvas,
      inkRectPath(l.goKey, seed: 84, radius: 10),
      s.canCross(aboard) ? Pz.ochre : Pz.paperDeep,
    );
    drawText(canvas, 'Cross', l.goKey.center, 23);
    if (widget.args.highlight != null) drawHighlight(canvas, l.goKey);
  }

  void _token(Canvas canvas, RiverLayout l, RiverState s, int i, Offset at) {
    const inks = [Pz.indigo, Pz.brick, Pz.sage, Pz.plum, Pz.teal, Pz.ochre];
    final colour = switch (s.rule) {
      'outnumber' => s.kinds[i] == 'M' ? Pz.indigo : Pz.brick,
      'couples' => inks[s.kinds[i].toUpperCase().codeUnitAt(0) % inks.length],
      'weight' => s.kinds[i] == 'A' ? Pz.indigo : Pz.sage,
      _ => inks[i % inks.length],
    };
    drawInked(canvas, inkCirclePath(at, l.radius, seed: i + 2), colour);
    drawText(canvas, s.names[i], at, l.radius * .48, color: Pz.paper);
  }
}
