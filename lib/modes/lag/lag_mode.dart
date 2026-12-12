import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'lag_board.dart';
import 'lag_engine.dart';

class LagMode extends PuzzleMode {
  final Map<int, LagEngine> _engines = {};
  LagEngine _engine(Map<String, dynamic> json) =>
      _engines.putIfAbsent(json['id'] as int, () => LagEngine(json));
  LagEngine _forState(LagState state) => _engines[state.levelId]!;

  @override
  String get id => 'lag';
  @override
  String get title => 'Lag';
  @override
  String get rulesText =>
      'Inputs take two turns to arrive. The two arrows in the queue show what is coming. Swipe to queue a direction or tap Wait. Walls stop a move. Spikes are dangerous on even turns; avoid the patrolling guards and reach the exit.';
  @override
  Color get accent => const Color(0xff65a7ec);
  @override
  LagState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  LagState? applyInput(dynamic state, Object input) {
    if (input is! String) return null;
    final command = input.startsWith('swipe_') ? input.substring(6) : input;
    final lag = state as LagState;
    return _forState(lag).input(lag, command);
  }

  @override
  bool isWon(dynamic state) => (state as LagState).won;
  @override
  bool isLost(dynamic state) => (state as LagState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final lag = state as LagState;
    return LagBoard(engine: _forState(lag), state: lag, onInput: onInput);
  }
}
