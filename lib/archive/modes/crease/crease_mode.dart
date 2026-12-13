import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'crease_board.dart';
import 'crease_engine.dart';

class CreaseMode extends PuzzleMode {
  final Map<int, CreaseEngine> _engines = {};
  CreaseEngine _engine(Map<String, dynamic> level) =>
      _engines.putIfAbsent(level['id'] as int, () => CreaseEngine(level));
  CreaseEngine _forState(CreaseState state) => _engines[state.levelId]!;
  @override
  String get id => 'crease';
  @override
  String get title => 'Crease';
  @override
  String get rulesText =>
      'Fold the smaller side of a crease onto the larger side. Markers move and stack with the paper. Pair every uppercase target ring with a lowercase dot of the same colour before the fold limit.';
  @override
  Color get accent => const Color(0xffffa94d);
  @override
  CreaseState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  CreaseState? applyInput(dynamic state, Object input) {
    if (input is! String || !input.startsWith('fold:')) return null;
    final parts = input.split(':');
    if (parts.length != 4) return null;
    final crease = state as CreaseState;
    return _forState(crease)
        .fold(crease, parts[1], parts[2], int.tryParse(parts[3]) ?? -1);
  }

  @override
  bool isWon(dynamic state) => (state as CreaseState).won;
  @override
  bool isLost(dynamic state) => (state as CreaseState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final crease = state as CreaseState;
    return CreaseBoard(
      engine: _forState(crease),
      state: crease,
      onInput: onInput,
    );
  }
}
