import 'package:material_ui/material_ui.dart';

import '../core/level_loader.dart';
import '../core/mode_registry.dart';
import '../core/puzzle_mode.dart';
import 'game_screen.dart';

class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key, required this.modes});
  final List<PuzzleMode> modes;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Learn a mode')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Each tutorial is three short playable puzzles. You can replay them anytime.',
          style: TextStyle(color: Color(0xff9a9ba3)),
        ),
        const SizedBox(height: 12),
        for (final entry in ModeRegistry.entries(modes))
          Card(
            child: ListTile(
              leading: Icon(Icons.school_outlined, color: entry.accent),
              title: Text(entry.title),
              subtitle: const Text('3 interactive lessons'),
              onTap: entry.mode == null
                  ? null
                  : () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TutorialFlowScreen(mode: entry.mode!),
                      ),
                    ),
            ),
          ),
      ],
    ),
  );
}

class TutorialFlowScreen extends StatefulWidget {
  const TutorialFlowScreen({super.key, required this.mode});
  final PuzzleMode mode;
  @override
  State<TutorialFlowScreen> createState() => _TutorialFlowScreenState();
}

class _TutorialFlowScreenState extends State<TutorialFlowScreen> {
  late final Future<List<Map<String, dynamic>>> _levels = LevelLoader.levels(
    widget.mode.id,
  );
  bool _started = false;
  int _step = 0;

  static const _tips = <String, List<String>>{
    'tide': [
      'Swipe once to move. Watch the water timer above the board.',
      'Crates raise your standing height. Use them to reach the exit safely.',
      'Plan the route before the next rise; a legal step can still leave you underwater.',
    ],
    'echo_steps': [
      'Move, then End run to record an echo of your route.',
      'Echoes replay in sync. Leave one standing on a plate to hold its door open.',
      'Use separate runs to hold multiple plates while you reach the exit.',
    ],
    'crease': [
      'Fold the smaller side onto the larger side along a seam.',
      'Every marker on the paper moves and stacks when that side flips.',
      'Look for folds that align matching colors while staying within the fold limit.',
    ],
    'inkblot': [
      'Choose a drop, then tap a starting cell to make a splash.',
      'Ink travels by grid distance, stops at walls, and cannot cross earlier ink.',
      'Keep every splash inside the silhouette; outside ink cannot be removed.',
    ],
    'weight_of_words': [
      'Tap tray letters to add them to the selected pan.',
      'Each letter has a fixed mass. Build a dictionary word with the target total.',
      'On two-scale puzzles, reserve letters carefully before switching pans.',
    ],
    'migration': [
      'Swipe to move the leader; the rest of the flock follows its trail.',
      'Follower delay changes which earlier positions they occupy.',
      'Land only when every bird is on a different target ring.',
    ],
    'lag': [
      'Your swipe enters a two-step queue. Check the arrows before acting.',
      'Wait can advance the queue without adding a direction.',
      'Predict the turn when spikes rise and where each guard will patrol.',
    ],
    'reverse_domino': [
      'Tap empty cells to place pieces, then tap a piece to select it.',
      'Plain pieces push forward; split pieces also push to both sides.',
      'One push must reproduce every shown fall direction and use all pieces.',
    ],
  };

  void _next() {
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Tutorial complete'),
        content: Text(
          'You finished the ${widget.mode.title} lessons. Replay them anytime from Tutorials.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(this.context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _levels,
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          final levels = snapshot.data!;
          if (!_started)
            return Scaffold(
              appBar: AppBar(title: Text('${widget.mode.title} Tutorial')),
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(),
                    Text(
                      widget.mode.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(widget.mode.rulesText),
                    const SizedBox(height: 18),
                    const Text(
                      'Play the first three campaign puzzles with a short tip at each step.',
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => setState(() => _started = true),
                        child: const Text('Start lesson 1'),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            );
          final tips =
              _tips[widget.mode.id] ??
              const [
                'Learn the controls.',
                'Explore the core mechanic.',
                'Plan ahead.',
              ];
          return GameScreen(
            key: ValueKey('${widget.mode.id}-tutorial-$_step'),
            mode: widget.mode,
            level: _step + 1,
            json: levels[_step],
            onSolved: (_) {},
            onExit: () => Navigator.pop(context),
            onNext: _next,
            guideTitle: 'LESSON ${_step + 1} / 3',
            guideText: tips[_step],
          );
        },
      );
}
