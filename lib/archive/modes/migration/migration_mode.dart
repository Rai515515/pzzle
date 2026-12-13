import 'package:material_ui/material_ui.dart';

import '../../core/puzzle_mode.dart';
import 'migration_board.dart';
import 'migration_engine.dart';

class MigrationMode extends PuzzleMode {
  final Map<int, MigrationEngine> _engines = {};
  MigrationEngine _engine(Map<String, dynamic> level) =>
      _engines.putIfAbsent(level['id'] as int, () => MigrationEngine(level));
  MigrationEngine _forState(MigrationState state) => _engines[state.levelId]!;
  @override
  String get id => 'migration';
  @override
  String get title => 'Migration';
  @override
  String get rulesText =>
      'Swipe to move the leader. Followers trace the leader’s earlier positions, spaced by the level delay. The leader may cross the trail. Tap Land when the distinct flock cells match every target ring.';
  @override
  Color get accent => const Color(0xff79bf82);
  @override
  MigrationState loadLevel(Map<String, dynamic> json) =>
      _engine(json).initial();
  @override
  MigrationState? applyInput(dynamic state, Object input) {
    if (input is! String) return null;
    final migration = state as MigrationState;
    return _forState(
      migration,
    ).input(migration, input.startsWith('swipe_') ? input.substring(6) : input);
  }

  @override
  bool isWon(dynamic state) => (state as MigrationState).won;
  @override
  bool isLost(dynamic state) => (state as MigrationState).lost;
  @override
  int par(Map<String, dynamic> level) => level['par'] as int;
  @override
  Widget buildBoard(
    BuildContext context,
    dynamic state,
    ValueChanged<Object> onInput,
  ) {
    final migration = state as MigrationState;
    return MigrationBoard(engine: _forState(migration), state: migration);
  }
}
