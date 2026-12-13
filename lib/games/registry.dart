import '../core/game_ui.dart';
import 'flow/ui.dart';
import 'sokoban/ui.dart';
import 'sudoku/ui.dart';
import 'watersort/ui.dart';

/// All playable games, in home-screen order. Only the lead edits this file.
final List<GameUi<dynamic, dynamic>> allGames = [
  const SudokuUi(),
  const FlowUi(),
  const WaterSortUi(),
  const SokobanUi(),
];
