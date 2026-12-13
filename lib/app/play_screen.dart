import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/game_ui.dart';
import '../core/level.dart';
import '../core/session.dart';
import '../ui/hand.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import 'effects.dart';
import 'feedback.dart';
import 'page.dart';
import 'play_widgets.dart';
import 'scope.dart';

/// Gameplay for one level, or the interactive tutorial when [level] is 0.
class PlayScreen<S, M> extends StatefulWidget {
  const PlayScreen({
    super.key,
    required this.game,
    required this.pack,
    required this.level,
  });
  final GameUi<S, M> game;
  final GamePack pack;
  final int level;

  @override
  State<PlayScreen<S, M>> createState() => _PlayScreenState<S, M>();
}

class _PlayScreenState<S, M> extends State<PlayScreen<S, M>> {
  late int _level = widget.level;
  late Session<S, M> _session;
  int _step = 0;
  int _shake = 0;
  M? _highlight;
  String? _note;
  int? _stars;
  bool _bonus = false;
  Timer? _timer;
  Timer? _chime;
  bool _moved = false;
  Offset _touch = Offset.zero;
  int _ring = 0;

  GameUi<S, M> get game => widget.game;
  bool get _tutorial => _level == 0;
  LevelData get _data => widget.pack.levels[_level - 1];
  List<TutorialStep> get _steps => widget.pack.tutorial.steps;
  TutorialStep? get _current =>
      _tutorial && _step < _steps.length ? _steps[_step] : null;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _chime?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    _chime?.cancel();
    _ring = 0;
    _step = 0;
    _stars = null;
    _bonus = false;
    _highlight = null;
    _note = null;
    _session = _tutorial
        ? Session(game.engine, widget.pack.tutorial.data, [
            for (final s in _steps) s.move,
          ])
        : Session(game.engine, _data.data, _data.solution);
    _prepareStep();
  }

  void _prepareStep() {
    final step = _current;
    if (step == null) return;
    _highlight = game.engine.decodeMove(step.move);
    if (step.demo) {
      _timer = Timer(const Duration(milliseconds: 2300), () {
        if (!mounted) return;
        setState(() {
          _session.play(game.engine.decodeMove(step.move));
          _advance();
        });
        AppScope.of(context).feedback.play(Sfx.place);
      });
    }
  }

  void _advance() {
    _step++;
    _highlight = null;
    if (_step < _steps.length) {
      _prepareStep();
    } else {
      _finishTutorial();
    }
  }

  void _finishTutorial() {
    final scope = AppScope.of(context);
    _stars = 0;
    // Saved after this frame so listeners never rebuild during a build.
    scheduleMicrotask(() => scope.progress.finishTutorial(game.id));
    _celebrate(scope.feedback);
  }

  /// The solving chord, then a second one as the card lands.
  void _celebrate(Feedbacker feedback) {
    feedback.play(Sfx.win);
    _chime = Timer(
      const Duration(milliseconds: 900),
      () => feedback.play(Sfx.complete),
    );
  }

  bool _play(M move) {
    _moved = true; // answered below, so no extra tick on release
    final scope = AppScope.of(context);
    final step = _current;
    final blocked =
        step != null &&
        (step.demo ||
            !game.engine.sameMove(move, game.engine.decodeMove(step.move)));
    final ok = _stars == null && !blocked && _session.play(move);
    setState(() {
      if (!ok) {
        _shake++;
        return;
      }
      _note = null;
      _ring++;
      if (_tutorial) {
        _advance();
      } else {
        _highlight = null;
        if (_session.solved) _win();
      }
    });
    scope.feedback.play(ok ? Sfx.place : Sfx.invalid);
    return ok;
  }

  void _win() {
    final scope = AppScope.of(context);
    _stars = starsFor(
      kind: game.kind,
      moves: _session.moveCount,
      par: _data.par,
      hints: _session.hintsUsed,
      mistakes: _session.mistakes,
    );
    _bonus = scope.progress.record(game.id, _level, _stars!);
    _celebrate(scope.feedback);
  }

  /// A touch that selects rather than moves still answers with a tick.
  void _released(Offset at) {
    _touch = at;
    final feedback = AppScope.of(context).feedback;
    scheduleMicrotask(() {
      if (!_moved) feedback.play(Sfx.tap);
    });
  }

  void _hint() {
    final progress = AppScope.of(context).progress;
    if (progress.hints <= 0) {
      setState(() => _note = 'No hints left. Earn one with 3 stars.');
      return;
    }
    final hint = _session.hint();
    if (hint == null) return;
    progress.useHint();
    _session.hintsUsed++;
    setState(() {
      _highlight = hint.move;
      _note = hint.isUndo
          ? 'Undo a step: this path is stuck.'
          : 'Try the marked move.';
    });
  }

  void _change(VoidCallback action) => setState(() {
    action();
    _highlight = null;
    _note = null;
  });

  String get _status {
    if (_tutorial) return _current?.text ?? 'Well done!';
    if (_note != null) return _note!;
    if (_session.lost) return 'Stuck. Undo or reset.';
    return game.kind == GameKind.moves
        ? 'Moves ${_session.moveCount}  ·  par ${_data.par}'
        : 'Mistakes ${_session.mistakes}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    final still = reducedMotionOf(context);
    final title = _tutorial
        ? '${game.title} · Tutorial'
        : '${game.title} · $_level';
    return PaperPage(
      title: title,
      actions: [
        GlyphButton(
          Glyph.help,
          'Rules',
          () => showRules(context, game.title, game.rules),
        ),
      ],
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    if (!_tutorial)
                      Text(
                        _data.title,
                        textAlign: TextAlign.center,
                        style: Pz.title(21, Pz.inkSoft),
                      ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _status,
                        textAlign: TextAlign.center,
                        style: Pz.text(15, Pz.ink, true),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Pulse(
                    active: _session.solved && !still,
                    child: Shaker(
                      trigger: _shake,
                      enabled: !still,
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final size = box.biggest;
                          final hand = _current != null && _highlight != null;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: Listener(
                                  onPointerDown: (e) {
                                    _moved = false;
                                    _touch = e.localPosition;
                                  },
                                  onPointerUp: (e) =>
                                      _released(e.localPosition),
                                  child: game.buildBoard(
                                    context,
                                    BoardArgs<S, M>(
                                      state: _session.state,
                                      play: _play,
                                      highlight: _highlight,
                                      solved: _session.solved,
                                      reducedMotion: still,
                                    ),
                                  ),
                                ),
                              ),
                              if (_ring > 0 && !still)
                                Positioned.fill(
                                  child: TapRing(trigger: _ring, at: _touch),
                                ),
                              if (hand)
                                Positioned.fill(
                                  child: HandOverlay(
                                    key: ValueKey(_step),
                                    path: game.handPath(
                                      _session.state,
                                      _highlight as M,
                                      size,
                                    ),
                                    reducedMotion: still,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              if (!_tutorial)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    GlyphButton(
                      Glyph.undo,
                      'Undo',
                      _session.canUndo && _stars == null
                          ? () => _change(_session.undo)
                          : null,
                    ),
                    GlyphButton(
                      Glyph.redo,
                      'Redo',
                      _session.canRedo && _stars == null
                          ? () => _change(_session.redo)
                          : null,
                    ),
                    GlyphButton(
                      Glyph.reset,
                      'Reset',
                      _stars == null ? () => _change(_session.reset) : null,
                    ),
                    GlyphButton(
                      Glyph.hint,
                      'Hint',
                      _stars == null ? _hint : null,
                      badge: '${progress.hints}',
                    ),
                  ],
                ),
              const SizedBox(height: 6),
            ],
          ),
          if (_stars != null)
            WinOverlay(
              stars: _tutorial ? null : _stars,
              bonus: _bonus,
              accent: game.accent,
              reducedMotion: still,
              nextLabel: _tutorial
                  ? 'Play level 1'
                  : (_level < 5 ? 'Next level' : null),
              onNext: () => setState(() {
                _level++;
                _start();
              }),
              onReplay: () => setState(_start),
              onLevels: () => Navigator.of(context).pop(),
            ),
        ],
      ),
    );
  }
}
