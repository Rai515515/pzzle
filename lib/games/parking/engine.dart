import '../../core/engine.dart';

class Car {
  const Car(this.x, this.y, this.length, this.across);
  final int x;
  final int y;
  final int length;

  /// True when the car lies horizontally.
  final bool across;
}

class LotState {
  const LotState(this.w, this.h, this.exit, this.cars, this.walls);
  final int w;
  final int h;
  final int exit;
  final List<Car> cars;
  final Set<int> walls;

  List<int> cellsOf(Car c) => [
    for (var i = 0; i < c.length; i++)
      c.across ? c.y * w + c.x + i : (c.y + i) * w + c.x,
  ];
}

/// Slide [car] by [by] squares along its axis.
typedef Slide = ({int car, int by});

class LotEngine extends PuzzleEngine<LotState, Slide> {
  const LotEngine();

  @override
  LotState load(Map<String, dynamic> data) {
    final w = data['w'] as int;
    return LotState(
      w,
      data['h'] as int,
      data['exit'] as int,
      List.unmodifiable([
        for (final c in data['cars'] as List)
          Car((c as List)[0] as int, c[1] as int, c[2] as int, c[3] == 'h'),
      ]),
      {
        for (final p in (data['walls'] as List?) ?? const [])
          ((p as List)[1] as int) * w + (p[0] as int),
      },
    );
  }

  @override
  List<Slide> legalMoves(LotState s) => [
    for (var k = 0; k < s.cars.length; k++)
      for (var by = -s.w; by <= s.w; by++)
        if (apply(s, (car: k, by: by)) != null) (car: k, by: by),
  ];

  @override
  LotState? apply(LotState s, Slide m) {
    if (m.car < 0 || m.car >= s.cars.length || m.by == 0) return null;
    final car = s.cars[m.car];
    final busy = {...s.walls};
    for (var k = 0; k < s.cars.length; k++) {
      if (k != m.car) busy.addAll(s.cellsOf(s.cars[k]));
    }
    final step = m.by.sign;
    var moved = car;
    for (var i = 0; i < m.by.abs(); i++) {
      moved = Car(
        moved.x + (car.across ? step : 0),
        moved.y + (car.across ? 0 : step),
        car.length,
        car.across,
      );
      final along = car.across ? moved.x : moved.y;
      if (along < 0 || along + car.length > (car.across ? s.w : s.h))
        return null;
      if (s.cellsOf(moved).any(busy.contains)) return null;
    }
    final cars = List.of(s.cars)..[m.car] = moved;
    return LotState(s.w, s.h, s.exit, List.unmodifiable(cars), s.walls);
  }

  /// The red car (first) has reached the gate on the right edge.
  @override
  bool isSolved(LotState s) => s.cars.first.x + s.cars.first.length == s.w;

  @override
  Object encodeMove(Slide m) => [m.car, m.by];

  @override
  Slide decodeMove(Object? json) {
    final l = json! as List;
    return (car: l[0] as int, by: l[1] as int);
  }
}
