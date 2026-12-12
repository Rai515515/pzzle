import 'package:material_ui/material_ui.dart';

import '../core/campaign_level.dart';
import '../core/game_module.dart';
import '../core/game_session.dart';

class GamePlayScreen<S> extends StatefulWidget {
  const GamePlayScreen({
    super.key,
    required this.module,
    required this.level,
    required this.onSolved,
    this.showTutorial = false,
    required this.onTutorialComplete,
    required this.onTutorialSkip,
    required this.onDisableTutorials,
  });

  final GameModule<S> module;
  final CampaignLevel level;
  final Future<void> Function(int moves) onSolved;
  final bool showTutorial;
  final VoidCallback onTutorialComplete;
  final VoidCallback onTutorialSkip;
  final VoidCallback onDisableTutorials;

  @override
  State<GamePlayScreen<S>> createState() => _GamePlayScreenState<S>();
}

class _GamePlayScreenState<S> extends State<GamePlayScreen<S>> {
  late final GameSession<S> _session;
  int _hint = -1;
  bool _dialogOpen = false;
  bool _tutorialActive = false;
  bool _demoRunning = false;
  bool _demoStarted = false;
  int _tutorialBeat = 0;

  @override
  void initState() {
    super.initState();
    _session = GameSession(module: widget.module, level: widget.level);
    _tutorialActive = widget.showTutorial && widget.level.id == 1;
    if (_tutorialActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _demonstrate());
    }
  }

  void _input(Object action) {
    if (_demoRunning) return;
    if (_session.apply(action)) {
      _advanceTutorial();
      setState(() {});
      if (widget.module.isWon(_session.state)) _finish(won: true);
      if (widget.module.isLost(_session.state)) _finish(won: false);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(widget.module.explainInvalid(_session.state, action)),
          ),
        );
    }
  }

  Future<void> _demonstrate() async {
    if (!_tutorialActive || _demoStarted || !mounted) return;
    _demoStarted = true;
    final action = widget.module.tutorial.demonstrationAction;
    if (action == null) return;
    setState(() => _demoRunning = true);
    if (_session.apply(action)) {
      setState(() {});
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
    if (!mounted) return;
    _session.reset();
    setState(() {
      _demoRunning = false;
      _tutorialBeat = widget.module.tutorial.beats.isEmpty ? 0 : 1;
    });
  }

  void _advanceTutorial() {
    if (!_tutorialActive) return;
    final tutorial = widget.module.tutorial;
    while (_tutorialBeat < tutorial.beats.length &&
        tutorial.isSatisfied(_session.state, _tutorialBeat)) {
      _tutorialBeat++;
    }
    if (_tutorialBeat == tutorial.beats.length) {
      _tutorialActive = false;
      widget.onTutorialComplete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tutorial complete. You are ready to play.'),
        ),
      );
    }
  }

  void _skipTutorial({bool disableFuture = false}) {
    setState(() => _tutorialActive = false);
    widget.onTutorialSkip();
    if (disableFuture) widget.onDisableTutorials();
  }

  void _resetTutorial() {
    _session.reset();
    _tutorialBeat = 0;
    _demoStarted = false;
    _tutorialActive = true;
    _demonstrate();
  }

  Future<void> _pause() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xff171e29),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              const ListTile(
                title: Text('Paused'),
                subtitle: Text('Your puzzle state is saved in this session.'),
              ),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Resume'),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _session.reset();
                  setState(() {});
                },
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset level'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finish({required bool won}) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    if (won) await widget.onSolved(_session.actionCount);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(won ? 'Puzzle solved' : 'Try another approach'),
        content: Text(
          won
              ? '${widget.level.title} complete in ${_session.actionCount} actions.'
              : widget.module.explainFailure(_session.state),
        ),
        actions: [
          if (!won)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _dialogOpen = false;
                _session.reset();
                setState(() {});
              },
              child: const Text('Reset'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(won ? 'Back to campaign' : 'Continue'),
          ),
        ],
      ),
    );
    _dialogOpen = false;
    if (won && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff0d1118),
    appBar: AppBar(
      backgroundColor: const Color(0xff0d1118),
      title: Text(widget.level.title),
      actions: [
        IconButton(
          tooltip: 'Pause',
          onPressed: _pause,
          icon: const Icon(Icons.pause_circle_outline),
        ),
        IconButton(
          tooltip: 'Undo',
          onPressed: _session.canUndo
              ? () {
                  _session.undo();
                  setState(() {});
                }
              : null,
          icon: const Icon(Icons.undo),
        ),
        IconButton(
          tooltip: 'Reset level',
          onPressed: () {
            _session.reset();
            _hint = -1;
            setState(() {});
          },
          icon: const Icon(Icons.restart_alt),
        ),
        IconButton(
          tooltip: 'Hint',
          onPressed: widget.level.hints.isEmpty
              ? null
              : () {
                  setState(
                    () => _hint = (_hint + 1).clamp(
                      0,
                      widget.level.hints.length - 1,
                    ),
                  );
                },
          icon: const Icon(Icons.lightbulb_outline),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.level.objective,
                  style: const TextStyle(
                    color: Color(0xffe5e9f0),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MetaChip(label: '${_session.actionCount} actions'),
                    const SizedBox(width: 7),
                    _MetaChip(label: 'par ${widget.level.par}'),
                    const SizedBox(width: 7),
                    _MetaChip(label: 'difficulty ${widget.level.difficulty}/5'),
                  ],
                ),
                if (_hint >= 0) ...[
                  const SizedBox(height: 9),
                  Text(
                    widget.level.hints[_hint],
                    style: TextStyle(color: widget.module.accent, fontSize: 13),
                  ),
                ],
                if (_tutorialActive &&
                    widget.module.tutorial.beats.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _TutorialCard(
                    accent: widget.module.accent,
                    beat:
                        widget.module.tutorial.beats[_tutorialBeat
                            .clamp(0, widget.module.tutorial.beats.length - 1)
                            .toInt()],
                    demoRunning: _demoRunning,
                    onSkip: _skipTutorial,
                    onDisable: () => _skipTutorial(disableFuture: true),
                    onReset: _resetTutorial,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: widget.module.buildBoard(context, _session.state, _input),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TutorialCard extends StatelessWidget {
  const _TutorialCard({
    required this.accent,
    required this.beat,
    required this.demoRunning,
    required this.onSkip,
    required this.onDisable,
    required this.onReset,
  });
  final Color accent;
  final TutorialBeat beat;
  final bool demoRunning;
  final VoidCallback onSkip, onDisable, onReset;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: .1),
      border: Border(left: BorderSide(color: accent, width: 3)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                beat.title,
                style: TextStyle(color: accent, fontWeight: FontWeight.w700),
              ),
            ),
            if (demoRunning)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          beat.prompt,
          style: const TextStyle(color: Color(0xffdce3ed), fontSize: 13),
        ),
        if (beat.actionLabel.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            beat.actionLabel,
            style: const TextStyle(color: Color(0xff96a5b6), fontSize: 11),
          ),
        ],
        Wrap(
          spacing: 4,
          children: [
            TextButton(onPressed: onReset, child: const Text('Reset tutorial')),
            TextButton(onPressed: onSkip, child: const Text('Skip')),
            TextButton(
              onPressed: onDisable,
              child: const Text('Disable future tutorials'),
            ),
          ],
        ),
      ],
    ),
  );
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xff1a2330),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        label,
        style: const TextStyle(color: Color(0xffaab2bf), fontSize: 11),
      ),
    ),
  );
}
