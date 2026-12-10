import 'package:flutter/material.dart';

import 'core/level_loader.dart';
import 'core/mode_registry.dart';
import 'core/progress_store.dart';
import 'core/puzzle_mode.dart';
import 'modes/tide/tide_mode.dart';
import 'modes/echo_steps/echo_steps_mode.dart';
import 'modes/crease/crease_mode.dart';
import 'modes/inkblot/inkblot_mode.dart';
import 'modes/migration/migration_mode.dart';
import 'modes/weight_of_words/weight_of_words_mode.dart';
import 'modes/lag/lag_mode.dart';
import 'modes/reverse_domino/reverse_domino_mode.dart';
import 'shell/game_screen.dart';
import 'shell/home_screen.dart';
import 'shell/level_select_screen.dart';
import 'shell/mode_select_screen.dart';
import 'shell/settings_screen.dart';
import 'shell/theme.dart';
import 'shell/tutorial_screen.dart';

void main() => runApp(
  PzzleApp(
    modes: [
      TideMode(),
      EchoStepsMode(),
      CreaseMode(),
      InkblotMode(),
      WeightOfWordsMode(),
      MigrationMode(),
      LagMode(),
      ReverseDominoMode(),
    ],
  ),
);

class PzzleApp extends StatefulWidget {
  const PzzleApp({super.key, this.modes = const [], this.store});
  final List<PuzzleMode> modes;
  final ProgressStore? store;

  @override
  State<PzzleApp> createState() => _PzzleAppState();
}

class _PzzleAppState extends State<PzzleApp> {
  late final ProgressStore _store = widget.store ?? ProgressStore();
  Map<String, int> _counts = {};

  Future<void> _refreshProgress() async {
    final counts = <String, int>{};
    for (final mode in widget.modes) {
      counts[mode.id] = (await _store.solved(mode.id)).length;
    }
    if (mounted) setState(() => _counts = counts);
  }

  Future<void> _settings(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => SettingsScreen(store: _store)),
    );
    await _refreshProgress();
  }

  Future<void> _tutorial(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => TutorialScreen(modes: widget.modes)),
    );
  }

  Future<void> _play(BuildContext context) async {
    await _refreshProgress();
    if (!context.mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => ModeSelectScreen(
          modes: ModeRegistry.entries(widget.modes),
          progress: _counts,
          onSettings: () => _settings(context),
          onSelect: (entry) {
            if (entry.mode != null) _openLevels(context, entry);
          },
        ),
      ),
    );
    await _refreshProgress();
  }

  Future<void> _openLevels(BuildContext context, ModeEntry entry) async {
    final levels = await LevelLoader.levels(entry.id);
    if (!context.mounted) return;
    final solved = await _store.solved(entry.id);
    if (!context.mounted) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => LevelSelectScreen(
          title: entry.title,
          accent: entry.accent,
          pars: levels.map(entry.mode!.par).toList(),
          solved: solved,
          onSelect: (level) => _openGame(context, entry.mode!, level, levels),
        ),
      ),
    );
  }

  Future<void> _openGame(
    BuildContext context,
    PuzzleMode mode,
    int level,
    List<Map<String, dynamic>> levels,
  ) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => GameScreen(
          mode: mode,
          level: level,
          json: levels[level - 1],
          onSolved: (moves) => _store.record(mode.id, level, moves),
          onExit: () => Navigator.pop(context),
          onNext: () {
            Navigator.pop(context);
            if (level < levels.length)
              _openGame(context, mode, level + 1, levels);
          },
        ),
      ),
    );
    await _refreshProgress();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pzzle',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(),
    builder: (context, child) => ColoredBox(
      color: const Color(0xFF0B0B10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
    ),
    home: Builder(
      builder: (context) => HomeScreen(
        onPlay: () => _play(context),
        onTutorial: () => _tutorial(context),
        onSettings: () => _settings(context),
      ),
    ),
  );
}
