import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'tide_board.dart';
import 'tide_engine.dart';

class TideMode extends PuzzleMode {
  @override
  String get id => 'tide';
  @override
  String get title => 'Tide';
  @override
  String get rulesText =>
      'Swipe to move. Water rises every few moves. Reach the exit before water overtakes your height. Push crates to add standing height; you can climb up one height at a time.';
  @override
  Color get accent => const Color(0xff54c7c0);

  final Map<int, TideEngine> _engines = {};
  TideEngine _engine(Map<String, dynamic> json) =>
      _engines.putIfAbsent(json['id'] as int, () => TideEngine(json));
  TideEngine _forState(TideState state) => _engines[state.levelId]!;

  @override
  TideState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  TideState? applyInput(dynamic state, Object input) {
    if (input is! String || !input.startsWith('swipe_')) return null;
    final direction = input.substring(6);
    final tide = state as TideState;
    return _forState(tide).move(tide, direction);
  }

  @override
  bool isWon(dynamic state) => (state as TideState).won;
  @override
  bool isLost(dynamic state) => (state as TideState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final tide = state as TideState;
    final engine = _forState(tide);
    return TideBoard(engine: engine, state: tide, onInput: onInput);
  }
}
