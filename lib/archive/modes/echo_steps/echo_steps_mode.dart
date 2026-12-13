import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'echo_steps_board.dart';
import 'echo_steps_engine.dart';

class EchoStepsMode extends PuzzleMode {
  final Map<int, EchoStepsEngine> _engines = {};
  EchoStepsEngine _engine(Map<String, dynamic> json) =>
      _engines.putIfAbsent(json['id'] as int, () => EchoStepsEngine(json));
  EchoStepsEngine _forState(EchoState state) => _engines[state.levelId]!;

  @override
  String get id => 'echo_steps';
  @override
  String get title => 'Echo Steps';
  @override
  String get rulesText =>
      'Each run starts at P. End a run to record your steps as an echo. Echoes replay in sync and hold matching plates (a/b/c) to open doors (A/B/C). They do not block you. Reach E before using all runs.';
  @override
  Color get accent => const Color(0xffa487ff);
  @override
  EchoState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  EchoState? applyInput(dynamic state, Object input) {
    if (input is! String) return null;
    final command = input.startsWith('swipe_') ? input.substring(6) : input;
    final echo = state as EchoState;
    return _forState(echo).input(echo, command);
  }

  @override
  bool isWon(dynamic state) => (state as EchoState).won;
  @override
  bool isLost(dynamic state) => (state as EchoState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final echo = state as EchoState;
    return EchoStepsBoard(
      engine: _forState(echo),
      state: echo,
      onInput: onInput,
    );
  }
}
