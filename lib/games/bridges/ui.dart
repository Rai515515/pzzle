import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class BridgesUi extends GameUi<BridgeState, BridgeMove> {
  const BridgesUi();

  @override
  String get id => 'bridges';
  @override
  String get title => 'Bridges';
  @override
  String get tagline => 'Join all the islands';
  @override
  String get rules =>
      'Each island shows how many bridges touch it.\nBridges run straight, at most two between a pair.\nThey may not cross.\nEvery island must be connected to every other.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => Pz.teal;
  @override
  BridgeEngine get engine => const BridgeEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(
    BuildContext context,
    BoardArgs<BridgeState, BridgeMove> args,
  ) => BridgeBoard(args);

  @override
  List<Offset> handPath(BridgeState s, BridgeMove move, Size size) {
    final g = seaGeom(size, s);
    return [(islandAt(g, s, move.a) + islandAt(g, s, move.b)) / 2];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(10, 8, 180, 104), seed: 51, radius: 14),
    const Color(0xFFBBD5D6),
    width: 3,
  );
  for (final (a, b) in const [
    (Offset(46, 36), Offset(146, 36)),
    (Offset(146, 36), Offset(146, 90)),
  ]) {
    drawInkLine(
      canvas,
      a,
      b,
      width: 7,
      color: const Color(0xFF8E6A45),
      seed: 3,
    );
    drawInkLine(canvas, a, b, width: 1.2);
  }
  drawInkLine(
    canvas,
    const Offset(46, 36),
    const Offset(46, 90),
    width: 7,
    color: const Color(0xFF8E6A45),
    seed: 4,
  );
  for (final (at, n) in const [
    (Offset(46, 36), '2'),
    (Offset(146, 36), '2'),
    (Offset(46, 90), '1'),
    (Offset(146, 90), '1'),
  ]) {
    drawInked(
      canvas,
      inkCirclePath(at, 18, seed: at.dx.toInt(), amp: 2),
      const Color(0xFFE8D3AC),
    );
    drawText(canvas, n, at, 22);
  }
  drawInked(
    canvas,
    inkPolyPath(const [
      Offset(80, 88),
      Offset(120, 88),
      Offset(108, 100),
      Offset(90, 100),
    ], seed: 6),
    Pz.brick,
  );
  drawInked(
    canvas,
    inkPolyPath(const [
      Offset(99, 58),
      Offset(99, 85),
      Offset(116, 85),
    ], seed: 7),
    Pz.paper,
  );
}
