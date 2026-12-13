# Pzzle

Twenty hand-drawn puzzle games, each with an interactive tutorial and five levels. Fully offline:
no ads, accounts, purchases or network calls.

Games: Sudoku, Nonogram, Minesweeper, Flow, Water Sort, Parking Jam, Sokoban, Arrows, Queens, Tango, Kakuro, Bridges, Light Up, Lights Out, Pipe Connect, Code Breaker, Untangle, Peg Solitaire, Block Fit, Laser Mirrors.

## Build
    flutter pub get
    flutter analyze
    flutter test
    flutter build web
    flutter build apk --debug

On a low-memory machine use `tool/fl.sh <args>` (waits for free RAM first).

## Layout
- `lib/core` engine contract, progress, stars. `lib/app` screens. `lib/ui` ink drawing kit.
- `lib/games/<id>` engine (pure Dart), board painter, game description.
- `assets/levels/<id>.json` levels and tutorial. `tools/verify/<id>.py` independent verifier.
- `docs/CONTRACT.md`, `docs/specs/<id>.md`, `LEVEL_CATALOGUE.md`.
- `lib|test|tool/archive` the earlier version of the app, kept for reference.
