import 'package:material_ui/material_ui.dart';

import '../core/puzzle_mode.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.mode,
    required this.level,
    required this.json,
    required this.onSolved,
    required this.onNext,
    required this.onExit,
    this.guideTitle,
    this.guideText,
  });
  final PuzzleMode mode;
  final int level;
  final Map<String, dynamic> json;
  final ValueChanged<int> onSolved;
  final VoidCallback onNext;
  final VoidCallback onExit;
  final String? guideTitle;
  final String? guideText;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late dynamic _state;
  final List<dynamic> _undo = [];
  int _moves = 0;
  bool _dialogShown = false;
  double _horizontalDrag = 0;
  double _verticalDrag = 0;

  @override
  void initState() {
    super.initState();
    _state = widget.mode.loadLevel(widget.json);
  }

  void _input(Object input) {
    if (_dialogShown) return;
    final next = widget.mode.applyInput(_state, input);
    if (next == null) return;
    setState(() {
      _undo.add(_state);
      _state = next;
      _moves++;
    });
    if (widget.mode.isWon(_state)) {
      widget.onSolved(_moves);
      _showWin();
    } else if (widget.mode.isLost(_state)) {
      _showLost();
    }
  }

  Future<void> _showWin() async {
    _dialogShown = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Puzzle solved'),
        content: Text('$_moves moves  ·  par ${widget.mode.par(widget.json)}'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onExit();
            },
            child: const Text('Levels'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onNext();
            },
            child: const Text('Next level'),
          ),
        ],
      ),
    );
  }

  Future<void> _showLost() async {
    _dialogShown = true;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Try again'),
        content: const Text('That move ended the run.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (mounted && _dialogShown) _reset();
  }

  void _reset() => setState(() {
    _state = widget.mode.loadLevel(widget.json);
    _moves = 0;
    _undo.clear();
    _dialogShown = false;
  });

  void _undoMove() {
    if (_undo.isEmpty) return;
    setState(() {
      _state = _undo.removeLast();
      _moves--;
      _dialogShown = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = (widget.json['w'] as num?)?.toInt() ?? 1;
    final height = (widget.json['h'] as num?)?.toInt() ?? 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mode.title),
        actions: [
          IconButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(widget.mode.title),
                content: Text(widget.mode.rulesText),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Got it'),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.help_outline),
            tooltip: 'Rules',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              if (widget.guideText != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.guideTitle ?? 'TUTORIAL',
                    style: TextStyle(
                      color: widget.mode.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.guideText!,
                    style: const TextStyle(color: Color(0xffbfc0c6)),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Text(
                    'LEVEL ${widget.level.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      letterSpacing: 1.5,
                      color: Color(0xff92939b),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'MOVES $_moves',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    'PAR ${widget.mode.par(widget.json)}',
                    style: const TextStyle(color: Color(0xff92939b)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: width / height,
                    child: GestureDetector(
                      onHorizontalDragStart: (_) => _horizontalDrag = 0,
                      onHorizontalDragUpdate: (details) =>
                          _horizontalDrag += details.delta.dx,
                      onHorizontalDragEnd: (_) {
                        final delta = _horizontalDrag;
                        _horizontalDrag = 0;
                        if (delta != 0) {
                          _input(delta < 0 ? 'swipe_left' : 'swipe_right');
                        }
                      },
                      onVerticalDragStart: (_) => _verticalDrag = 0,
                      onVerticalDragUpdate: (details) =>
                          _verticalDrag += details.delta.dy,
                      onVerticalDragEnd: (_) {
                        final delta = _verticalDrag;
                        _verticalDrag = 0;
                        if (delta != 0) {
                          _input(delta < 0 ? 'swipe_up' : 'swipe_down');
                        }
                      },
                      child: widget.mode.buildBoard(context, _state, _input),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _undoMove,
                      icon: const Icon(Icons.undo),
                      label: const Text('Undo'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reset'),
                    ),
                  ),
                ],
              ),
              if (widget.mode.id == 'lag') ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _input('wait'),
                    icon: const Icon(Icons.pause),
                    label: const Text('Wait'),
                  ),
                ),
              ],
              if (widget.mode.id == 'echo_steps') ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _input('end_run'),
                    icon: const Icon(Icons.skip_next),
                    label: const Text('End run'),
                  ),
                ),
              ],
              if (widget.mode.id == 'migration') ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _input('land'),
                    icon: const Icon(Icons.flag),
                    label: const Text('Land'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
