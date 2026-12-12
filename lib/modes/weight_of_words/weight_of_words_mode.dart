import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'weight_of_words_board.dart';
import 'weight_of_words_engine.dart';

class WeightOfWordsMode extends PuzzleMode {
  final Map<int, WeightOfWordsEngine> _engines = {};
  WeightOfWordsEngine _engine(Map<String, dynamic> level) =>
      _engines.putIfAbsent(
        level['id'] as int,
        () => WeightOfWordsEngine(
          level,
          (level['dictionary'] as List<dynamic>).cast<String>(),
        ),
      );
  WeightOfWordsEngine _forState(WeightState state) => _engines[state.levelId]!;
  @override
  String get id => 'weight_of_words';
  @override
  String get title => 'Weight of Words';
  @override
  String get rulesText =>
      'Build a dictionary word on each pan. Each letter has a fixed mass; every word must balance its scale target. A tray letter can be used only once. Tap letters to append, choose a scale to switch pans, and remove from the end.';
  @override
  Color get accent => const Color(0xfff0d365);
  @override
  WeightState loadLevel(Map<String, dynamic> json) => _engine(json).initial();
  @override
  WeightState? applyInput(dynamic state, Object input) {
    if (input is! String) return null;
    final word = state as WeightState;
    return _forState(word).input(word, input);
  }

  @override
  bool isWon(dynamic state) => (state as WeightState).won;
  @override
  bool isLost(dynamic state) => (state as WeightState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final word = state as WeightState;
    return WeightOfWordsBoard(
      engine: _forState(word),
      state: word,
      onInput: onInput,
    );
  }
}
