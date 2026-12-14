import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/daily.dart';
import '../core/game_ui.dart';
import '../core/level.dart';
import '../core/progress.dart';
import '../core/session.dart';
import '../ui/icons.dart';
import '../ui/kit.dart';
import 'board_stage.dart';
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
  Timer? _timer;
  Timer? _chime;
  bool _moved = false;
  Offset _touch = Offset.zero;
  int _ring = 0;
  late final Progress _progress;
  late final AppLifecycleListener _life;
  final Stopwatch _watch = Stopwatch();

  GameUi<S, M> get game => widget.game;
  bool get _tutorial => _level == 0;
  LevelData get _data => widget.pack.levels[_level - 1];
  List<TutorialStep> get _steps => widget.pack.tutorial.steps;
  TutorialStep? get _current =>
      _tutorial && _step < _steps.length ? _steps[_step] : null;

  @override
  void initState() {
    super.initState();
    _progress = context.getInheritedWidgetOfExactType<AppScope>()!.progress;
    _life = AppLifecycleListener(
      onHide: () {
        _flushTime();
        _watch.stop();
      },
      onShow: () {
        if (_stars == null) _watch.start();
      },
    );
    _start();
  }

  void _flushTime() {
    _progress.addPlayed(_watch.elapsedMilliseconds);
    _watch.reset();
  }

  /// Written after every change, so closing the app loses nothing.
  void _keep() {
    if (_tutorial || _stars != null) return;
    _flushTime();
    _progress.saveLevel(
      game.id,
      _level,
      _session.encodedHistory,
      _session.mistakes,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _chime?.cancel();
    _flushTime();
    _life.dispose();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    _chime?.cancel();
    _ring = 0;
    _step = 0;
    _stars = null;
    _highlight = null;
    _note = null;
    _session = _tutorial
        ? Session(game.engine, widget.pack.tutorial.data, [
            for (final s in _steps) s.move,
          ])
        : Session(game.engine, _data.data, _data.solution);
    if (!_tutorial) {
      final saved = _progress.saved(game.id, _level);
      if (saved != null) _session.restore(saved.moves, saved.mistakes);
      _session.hintsUsed = _progress.hintsUsed(game.id, _level);
    }
    _watch.start();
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
    _flushTime();
    _watch.stop();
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
        if (_session.solved) {
          _win();
        } else {
          _keep();
        }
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
    _flushTime();
    _watch.stop();
    _progress.record(game.id, _level, _stars!);
    final day = dayNumber(DateTime.now());
    if (scope.gameIds.isNotEmpty) {
      final pick = dailyPick(day, scope.gameIds.length);
      if (scope.gameIds[pick.game] == game.id && pick.level == _level) {
        _progress.completeDaily(day);
      }
    }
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
    if (_progress.hintsLeft(game.id, _level) <= 0) {
      setState(() => _note = 'No hints left on this level.');
      return;
    }
    final hint = _session.hint();
    if (hint == null) return;
    _progress.useHint(game.id, _level);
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
    _keep();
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
    AppScope.of(context); // rebuild when hints or settings change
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
                child: BoardStage<S, M>(
                  game: game,
                  state: _session.state,
                  play: _play,
                  highlight: _highlight,
                  solved: _session.solved,
                  still: still,
                  shake: _shake,
                  handStep: _current != null && _highlight != null
                      ? _step
                      : null,
                  ring: _ring,
                  ringAt: _touch,
                  onDown: (at) {
                    _moved = false;
                    _touch = at;
                  },
                  onUp: _released,
                ),
              ),
              if (!_tutorial)
                PlayBar(
                  onUndo: _session.canUndo && _stars == null
                      ? () => _change(_session.undo)
                      : null,
                  onRedo: _session.canRedo && _stars == null
                      ? () => _change(_session.redo)
                      : null,
                  onReset: _stars == null
                      ? () => _change(_session.reset)
                      : null,
                  onHint: _stars == null ? _hint : null,
                  hintsLeft: _progress.hintsLeft(game.id, _level),
                ),
              const SizedBox(height: 6),
            ],
          ),
          if (_stars != null)
            WinOverlay(
              stars: _tutorial ? null : _stars,
              accent: game.accent,
              reducedMotion: still,
              nextLabel: _tutorial
                  ? 'Play level 1'
                  : (_level < 5 && _progress.unlocked(game.id, _level + 1)
                        ? 'Next level'
                        : null),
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
