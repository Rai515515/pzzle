import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'engine.dart';

const _paints = [
  Pz.indigo,
  Pz.ochre,
  Pz.sage,
  Pz.plum,
  Pz.teal,
  Color(0xFF9A7B5B),
  Color(0xFF7D8A99),
];

GridGeom lotGeom(Size size, LotState s) => GridGeom(size, s.w, s.h, margin: 18);

Rect carRect(GridGeom g, LotState s, Car car) {
  final r = g.rect(car.y * s.w + car.x);
  return Rect.fromLTWH(
    r.left,
    r.top,
    g.cell * (car.across ? car.length : 1),
    g.cell * (car.across ? 1 : car.length),
  );
}

void drawCar(
  Canvas canvas,
  Rect r,
  Color paint,
  bool across,
  int seed, {
  bool target = false,
}) {
  final body = r.deflate(r.shortestSide * .09);
  drawInked(
    canvas,
    inkRectPath(body, seed: seed, radius: body.shortestSide * .32),
    paint,
    width: 2.6,
  );
  // Windscreen and rear window, seen from above.
  final along = across ? Offset(body.width, 0) : Offset(0, body.height);
  for (final (at, size) in [(.68, .16), (.24, .12)]) {
    final centre = (across ? body.centerLeft : body.topCenter) + along * at;
    final win = Rect.fromCenter(
      center: centre,
      width: across ? body.width * size : body.width * .66,
      height: across ? body.height * .66 : body.height * size,
    );
    drawInked(
      canvas,
      inkRectPath(win, seed: seed + 1, radius: 5),
      const Color(0xFFDCE7EA),
      width: 1.4,
    );
  }
  if (target)
    drawInked(
      canvas,
      starPath(body.center, body.shortestSide * .18),
      Pz.paper,
      width: 1.6,
    );
}

class LotBoard extends StatefulWidget {
  const LotBoard(this.args, {super.key});
  final BoardArgs<LotState, Slide> args;

  @override
  State<LotBoard> createState() => _LotBoardState();
}

class _LotBoardState extends State<LotBoard> {
  int? _car;
  Offset _from = Offset.zero;
  double _pull = 0;
  int? _picked;
  int? _released;
  double _releasedPull = 0;

  int? _carAt(GridGeom g, LotState s, Offset p) {
    for (var k = 0; k < s.cars.length; k++) {
      if (carRect(g, s, s.cars[k]).contains(p)) return k;
    }
    return null;
  }

  /// The furthest legal slide up to [wanted] squares.
  int _clamp(LotState s, int car, int wanted) {
    var by = 0;
    const engine = LotEngine();
    while (by != wanted &&
        engine.apply(s, (car: car, by: by + wanted.sign)) != null) {
      by += wanted.sign;
    }
    return by;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final s = widget.args.state;
      final g = lotGeom(box.biggest, s);
      return Ease<LotState>(
        state: s,
        still: widget.args.reducedMotion,
        builder: (from, t) => Touch(
        label: 'Car park. Drag a car along its length.',
        onTap: (p) {
          _released = null;
          final car = _carAt(g, s, p);
          if (car != null) return setState(() => _picked = car);
          final picked = _picked;
          final cell = g.indexAt(p);
          if (picked == null || cell == null) return;
          final c = s.cars[picked];
          final at = c.across ? cell % s.w : cell ~/ s.w;
          final from = c.across ? c.x : c.y;
          final by = at > from ? at - from - c.length + 1 : at - from;
          widget.args.play((car: picked, by: by));
        },
        onDragStart: (p) => setState(() {
          _released = null;
          _car = _carAt(g, s, p);
          _from = p;
          _pull = 0;
        }),
        onDragUpdate: (p) {
          final k = _car;
          if (k == null) return;
          final d = p - _from;
          final raw = s.cars[k].across ? d.dx : d.dy;
          final limit = _clamp(s, k, raw > 0 ? s.w : -s.w) * g.cell;
          setState(
            () => _pull = raw > 0 ? raw.clamp(0, limit) : raw.clamp(limit, 0),
          );
        },
        onDragEnd: () {
          final k = _car;
          final by = (_pull / g.cell).round();
          setState(() {
            _released = k;
            _releasedPull = _pull;
            _car = null;
            _pull = 0;
          });
          if (k != null && by != 0) widget.args.play((car: k, by: by));
        },
        painter: Draw((canvas, size) => _paint(canvas, g, s, from, t)),
        ),
      );
    },
  );

  void _paint(
    Canvas canvas,
    GridGeom g,
    LotState s,
    LotState? from,
    double t,
  ) {
    final c = g.cell;
    final lot = g.bounds;
    drawInked(
      canvas,
      inkRectPath(lot.inflate(12), seed: 22, radius: 14),
      const Color(0xFF8C857A),
      width: 3,
    );
    canvas.drawRect(lot, inkFill(const Color(0xFF5F5C57)));
    for (var x = 1; x < s.w; x++) {
      for (var y = 0; y < s.h; y++) {
        final top = lot.topLeft + Offset(x * c, y * c + c * .2);
        drawInkLine(
          canvas,
          top,
          top + Offset(0, c * .6),
          color: const Color(0x66F3ECDD),
          seed: x * 9 + y,
        );
      }
    }
    // The gate.
    final gate = Rect.fromLTWH(lot.right - 2, lot.top + s.exit * c, 16, c);
    canvas.drawRect(gate, inkFill(const Color(0xFFE8D3AC)));
    drawHatch(canvas, gate, color: Pz.ochre, width: 3, gap: 9);
    for (final wall in s.walls) {
      final at = g.center(wall);
      drawInked(
        canvas,
        inkCirclePath(at, c * .3, seed: wall),
        const Color(0xFF3B3833),
      );
      drawInked(
        canvas,
        inkPolyPath([
          at + Offset(0, -c * .3),
          at + Offset(c * .2, c * .2),
          at + Offset(-c * .2, c * .2),
        ], seed: wall),
        Pz.ochre,
      );
      drawInkLine(
        canvas,
        at + Offset(-c * .09, c * .02),
        at + Offset(c * .09, c * .02),
        width: 4,
        color: Pz.paper,
      );
    }
    final hl = widget.args.highlight;
    for (var k = 0; k < s.cars.length; k++) {
      final car = s.cars[k];
      var r = carRect(g, s, car);
      if (from != null && t < 1 && from.cars.length == s.cars.length) {
        var was = carRect(g, from, from.cars[k]);
        // A dragged car carries on from under the finger.
        if (k == _released)
          was = was.shift(
            car.across ? Offset(_releasedPull, 0) : Offset(0, _releasedPull),
          );
        r = Rect.lerp(was, r, t)!;
      }
      if (k == _car)
        r = r.shift(car.across ? Offset(_pull, 0) : Offset(0, _pull));
      drawCar(
        canvas,
        r,
        k == 0 ? Pz.brick : _paints[(k - 1) % _paints.length],
        car.across,
        k,
        target: k == 0,
      );
      if (k == _picked)
        canvas.drawPath(
          inkRectPath(r.deflate(2), seed: k, radius: 14),
          inkStroke(3, Pz.paper),
        );
    }
    if (hl != null) {
      final car = s.cars[hl.car];
      final shift = car.across ? Offset(hl.by * c, 0) : Offset(0, hl.by * c);
      canvas.drawPath(
        inkRectPath(
          carRect(g, s, car).shift(shift).deflate(5),
          seed: 3,
          radius: 14,
        ),
        inkStroke(4, const Color(0xFFF7D77A)),
      );
    }
  }
}
