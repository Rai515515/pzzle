import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'inkblot_board.dart';
import 'inkblot_engine.dart';

class InkblotMode extends PuzzleMode {
  final Map<int, InkblotEngine> _engines = {};
  InkblotEngine _engine(Map<String, dynamic> level) =>
      _engines.putIfAbsent(level['id'] as int, () => InkblotEngine(level));
  InkblotEngine _forState(InkblotState state) => _engines[state.levelId]!;
  @override
  String get id => 'inkblot';
  @override
  String get title => 'Inkblot';
  @override
  String get rulesText =>
      'Choose a drop strength, then tap an uninked cell. Ink spreads up to that many steps through open cells, stopping at walls and existing ink. Use every drop to cover the silhouette exactly; red ink outside it means the attempt cannot be solved.';
  @override
  Color get accent => const Color(0xffef7189);
  @override
  InkblotState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  InkblotState? applyInput(dynamic state, Object input) {
    if (input is! String) return null;
    final ink = state as InkblotState;
    return _forState(ink).input(ink, input);
  }

  @override
  bool isWon(dynamic state) => (state as InkblotState).won;
  @override
  bool isLost(dynamic state) => (state as InkblotState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final ink = state as InkblotState;
    return InkblotBoard(engine: _forState(ink), state: ink, onInput: onInput);
  }
}
