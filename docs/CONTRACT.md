# PZZLE build contract (read this before writing code)

## Machine rules
- Flutter commands ONLY via `tool/fl.sh <args>` (global lock; low RAM). Tests: `tool/fl.sh test -j 2 -r failures-only <path>`.
  Never run `flutter build` (orchestrator only). Do not kill processes you did not start.
- Subagents never run git commands that write (no add/commit/checkout/stash). Orchestrator commits.
- Material import is `package:material_ui/material_ui.dart` (NOT flutter/material.dart). Prefer widgets.dart.
- Files < 300 lines. No new packages. No network in the app.

## Layout
    lib/main.dart            entry
    lib/core/                pure-Dart contract + session/progress (+ game_ui.dart, the Flutter adapter)
    lib/ui/                  theme + hand-drawn component kit
    lib/app/                 screens
    lib/games/<id>/          engine*.dart (pure Dart, no Flutter imports), <id>_ui.dart, board*.dart, art*.dart
    lib/games/registry.dart  orchestrator only
    lib/archive/             old code, do not touch
    assets/levels/<id>.json  5 levels + tutorial
    test/games/<id>/         tests + fixtures.json (written by the Python verifier)
    tools/verify/<id>.py     independent verifier (stdlib only)
    docs/specs/<id>.md       rules spec
    docs/screens/<id>/       screenshots

## Engine (lib/core/engine.dart)
    abstract class PuzzleEngine<S, M> {
      const PuzzleEngine();
      S load(Map<String, dynamic> data);          // level "data" object -> immutable state
      List<M> legalMoves(S s);
      S? apply(S s, M move);                      // null = illegal; never mutates s
      bool isSolved(S s);                         // RULE CHECK only, never compare to stored answer
      bool isLost(S s) => false;
      Object encodeMove(M move);                  // JSON-safe (int/String/List/Map)
      M decodeMove(Object? json);
      bool isMistake(S before, M move, S after, List<M> solution) => false;  // only affects stars
      Hint<M>? hint(S s, List<M> solution);       // default: first solution move that would change s
    }
A `Hint` is `Hint.move(m)` or `Hint.undo()` (position can no longer follow the solution).
Move games must give a useful hint off the stored path too (live BFS/A* or Hint.undo()).

## Level file
    {"game":"<id>",
     "tutorial":{"data":{...},"steps":[{"move":..,"text":"max ~40 chars","demo":true|false}]},
     "levels":[{"id":1,"title":"..","concept":"what is NEW","par":0,"data":{...},
                "solution":[moves],"evidence":"witness|solvable|unique|enumerated"}]}
`par`: optimal move count for move games; 0 for logic games. `solution` = the Python verifier's solution.
Tutorial: its own small board (not one of the 5 levels). `demo:true` = animated hand performs it;
`demo:false` = player performs the highlighted move. Start with 1-2 demo steps, then hand over.

## UI (lib/core/game_ui.dart)
    enum GameKind { logic, moves }
    abstract class GameUi<S, M> {
      String get id; String get title; String get tagline; GameKind get kind; Color get accent;
      PuzzleEngine<S, M> get engine;
      Widget vignette(BuildContext c);                 // illustrated header art (CustomPainter)
      Widget buildBoard(BuildContext c, BoardArgs<S, M> a);
      List<Offset> handPath(S s, M move, Size boardSize);   // where the tutorial hand taps (1 pt) or drags (n pts)
    }
    class BoardArgs<S, M> { S state; bool Function(M move) play; M? highlight; bool solved; bool reducedMotion; }
`play` returns false for an illegal move: the board shows its own shake/flash feedback.
The board fills the box it is given (LayoutBuilder), including its own palette/number pad if any;
`handPath` uses the same geometry (share one layout function). Tap targets >= 48dp where the grid
allows; state is shown by shape/pattern, not colour alone. Highlight must be clearly visible.
Animate completion when `solved` turns true (skip if reducedMotion).

## Verifier (tools/verify/<id>.py)
`python3 tools/verify/<id>.py` — stdlib only, written from docs/specs/<id>.md, NOT by reading the Dart engine.
Reads assets/levels/<id>.json, IGNORES the stored solutions, solves each level and the tutorial itself,
proves uniqueness (deduction games) or optimal move count (move games), checks par, and writes
test/games/<id>/fixtures.json: {"levels":[{"id":1,"moves":[..],"evidence":"unique"}],"tutorial":{"moves":[..]}}
Exit code != 0 on any failure. Flag `--write-solutions` copies its solutions/evidence into the level file.

## Tests (test/games/<id>/)
- engine_test.dart: legal, illegal, boundary moves, win detection, at least one alternative-valid-win
  case where the rules allow it.
- crosscheck_test.dart: `crossCheck(ui, '<id>');` from test/support/crosscheck.dart (replays fixtures).
- shots_test.dart: `gameShots(ui);` from test/support/shots.dart (renders 5 levels + tutorial to docs/screens/<id>/).
