import '../core/game_ui.dart';
import 'sudoku/ui.dart';

/// All playable games, in home-screen order. Only the lead edits this file.
final List<GameUi<dynamic, dynamic>> allGames = [const SudokuUi()];
