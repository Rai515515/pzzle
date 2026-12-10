import 'package:flutter/material.dart';

import '../core/campaign_level.dart';
import '../core/game_module.dart';
import '../core/game_session.dart';

class GamePlayScreen<S> extends StatefulWidget {
  const GamePlayScreen({
    super.key,
    required this.module,
    required this.level,
    required this.onSolved,
  });

  final GameModule<S> module;
  final CampaignLevel level;
  final ValueChanged<int> onSolved;

  @override
  State<GamePlayScreen<S>> createState() => _GamePlayScreenState<S>();
}

class _GamePlayScreenState<S> extends State<GamePlayScreen<S>> {
  late final GameSession<S> _session;
  int _hint = -1;
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    _session = GameSession(module: widget.module, level: widget.level);
  }

  void _input(Object action) {
    if (_session.apply(action)) {
      setState(() {});
      if (widget.module.isWon(_session.state)) _finish(won: true);
      if (widget.module.isLost(_session.state)) _finish(won: false);
    }
  }

  Future<void> _finish({required bool won}) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    if (won) widget.onSolved(_session.actionCount);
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
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff0d1118),
    appBar: AppBar(
      backgroundColor: const Color(0xff0d1118),
      title: Text(widget.level.title),
      actions: [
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
