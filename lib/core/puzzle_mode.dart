import 'package:material_ui/material_ui.dart';

abstract class PuzzleMode {
  String get id;
  String get title;
  String get rulesText;
  Color get accent;

  dynamic loadLevel(Map<String, dynamic> json);
  dynamic applyInput(dynamic state, Object input);
  bool isWon(dynamic state);
  bool isLost(dynamic state);
  int par(Map<String, dynamic> level);
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  );
}
