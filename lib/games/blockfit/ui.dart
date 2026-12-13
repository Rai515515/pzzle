import 'package:flutter/widgets.dart';

import '../../core/game_ui.dart';
import '../../ui/grid.dart';
import '../../ui/kit.dart';
import 'board.dart';
import 'engine.dart';

class BlockFitUi extends GameUi<FitState, FitMove> {
  const BlockFitUi();

  @override
  String get id => 'blockfit';
  @override
  String get title => 'Block Fit';
  @override
  String get tagline => 'Every piece has its place';
  @override
  String get rules =>
      'Fill the tray with all the pieces.\nPick a piece, then tap a square for its top corner.\nTap a placed piece to take it back.\nOn turning levels, tap a picked piece again to rotate.';
  @override
  GameKind get kind => GameKind.logic;
  @override
  Color get accent => const Color(0xFF8E6A45);
  @override
  FitEngine get engine => const FitEngine();

  @override
  Widget vignette(BuildContext context) => const Vignette(_art);

  @override
  Widget buildBoard(BuildContext context, BoardArgs<FitState, FitMove> args) =>
      FitBoard(args);

  @override
  List<Offset> handPath(FitState s, FitMove move, Size size) {
    final l = FitLayout(size, s);
    if (move.origin < 0) {
      final at = s.placed[move.piece];
      return [
        at == null
            ? l.slots[move.piece].center
            : l.grid.center(s.footprint(move.piece, at.$1, at.$2)!.first),
      ];
    }
    return [
      l.slots[move.piece].center,
      l.grid.center(s.footprint(move.piece, move.origin, move.turn)!.first),
    ];
  }
}

void _art(Canvas canvas) {
  drawInked(
    canvas,
    inkRectPath(const Rect.fromLTWH(40, 4, 120, 112), seed: 121, radius: 10),
    const Color(0xFFB98E5C),
    width: 3,
  );
  const o = Offset(52, 12);
  drawBlock(canvas, o, 32, const [(0, 0), (0, 1), (0, 2), (1, 2)], 0);
  drawBlock(canvas, o, 32, const [(1, 0), (2, 0), (1, 1)], 3);
  drawBlock(canvas, o, 32, const [(2, 1), (2, 2)], 2);
}
