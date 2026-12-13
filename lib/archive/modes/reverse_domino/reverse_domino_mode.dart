import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'reverse_domino_board.dart';
import 'reverse_domino_engine.dart';

class ReverseDominoMode extends PuzzleMode {
  final Map<int, ReverseDominoEngine> _engines = {};
  ReverseDominoEngine _engine(Map<String, dynamic> json) =>
      _engines.putIfAbsent(json['id'] as int, () => ReverseDominoEngine(json));
  ReverseDominoEngine _forState(DominoState state) => _engines[state.levelId]!;

  @override
  String get id => 'reverse_domino';
  @override
  String get title => 'Reverse Domino';
  @override
  String get rulesText =>
      'Place all dominoes on empty cells. Tap a standing domino to select it, then swipe once to push. Plain pieces push forward; split pieces push forward and to both sides. Recreate every shown fallen direction exactly.';
  @override
  Color get accent => const Color(0xffda81dc);
  @override
  DominoState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  DominoState? applyInput(dynamic state, Object input) {
    if (input is! String) return null;
    final domino = state as DominoState;
    final engine = _forState(domino);
    if (input.startsWith('cell:')) {
      final cell = int.tryParse(input.substring(5));
      if (cell == null) return null;
      return engine.input(
        domino,
        domino.standing.containsKey(cell) ? 'select:$cell' : 'place:$cell',
      );
    }
    return engine.input(domino, input);
  }

  @override
  bool isWon(dynamic state) => (state as DominoState).won;
  @override
  bool isLost(dynamic state) {
    final domino = state as DominoState;
    return domino.didPush && !domino.won;
  }

  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final domino = state as DominoState;
    return ReverseDominoBoard(
      engine: _forState(domino),
      state: domino,
      onInput: onInput,
    );
  }
}
