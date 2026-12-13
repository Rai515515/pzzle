import 'package:material_ui/material_ui.dart';

import '../core/campaign_level.dart';
import '../core/campaign_loader.dart';
import '../core/campaign_progress.dart';
import '../core/game_module.dart';
import 'campaign_collection_screen.dart';
import 'campaign_map_screen.dart';
import 'game_play_screen.dart';

class ReconstructionApp extends StatefulWidget {
  const ReconstructionApp({super.key, required this.modules});
  final List<GameModule<dynamic>> modules;

  @override
  State<ReconstructionApp> createState() => _ReconstructionAppState();
}

class _ReconstructionAppState extends State<ReconstructionApp> {
  final _progress = const CampaignProgress();
  final _loader = CampaignLoader();
  Map<String, Set<int>> _solved = {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final result = <String, Set<int>>{};
    for (final module in widget.modules) {
      result[module.id] = (await _progress.solved(module.id)).keys.toSet();
    }
    if (mounted) setState(() => _solved = result);
  }

  Future<void> _open(GameModule<dynamic> module) async {
    try {
      final levels = await _loader.load(module.id);
      for (final level in levels) {
        if (!module.verifier.validate(level) ||
            !module.verifier.verifyWitness(level) ||
            level.alternateSolutions.any(
              (actions) =>
                  actions is! List<dynamic> ||
                  !module.verifier.verifyWitness(level, actions: actions),
            )) {
          throw FormatException(
            'Campaign ${module.id}/${level.id} failed independent verification.',
          );
        }
      }
      final scores = await _progress.solved(module.id);
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (context) => CampaignMapScreen(
            module: module,
            levels: levels,
            solved: scores.keys.toSet(),
            onSelect: (level) => _play(module, level),
            onRefresh: () async =>
                (await _progress.solved(module.id)).keys.toSet(),
            onReplayTutorial: () =>
                _play(module, levels.first, replayTutorial: true),
          ),
        ),
      );
      await _refresh();
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Campaign could not be opened: $error')),
      );
    }
  }

  Future<void> _play(
    GameModule<dynamic> module,
    CampaignLevel level, {
    bool replayTutorial = false,
  }) async {
    final showTutorial =
        level.id == 1 &&
        await _progress.shouldShowTutorial(module.id, replay: replayTutorial);
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => GamePlayScreen<dynamic>(
          module: module,
          level: level,
          showTutorial: showTutorial,
          onSolved: (moves) => _progress.record(module.id, level.id, moves),
          onTutorialComplete: () => _progress.markTutorialSeen(module.id),
          onTutorialSkip: () => _progress.markTutorialSeen(module.id),
          onDisableTutorials: () => _progress.setTutorialsDisabled(true),
        ),
      ),
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PZZLE',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff66dbc7),
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xff0d1118),
      useMaterial3: true,
    ),
    home: CampaignCollectionScreen(
      modules: widget.modules,
      progress: _solved,
      onOpen: _open,
    ),
  );
}
