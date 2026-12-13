# PZZLE state (resume from this file alone)

Branch: build/20-classics only. Brief: 20 games (list below), each tutorial + 5 hand-picked levels,
full offline shell, vector art. Contract: docs/CONTRACT.md. History: VERIFICATION_LOG.md.

## Rules in force
- Before every flutter build/test/analyze, gradle or agent: `tools/ramgate.sh [build]` (exit 75 = run again).
  `tool/fl.sh <args>` = lock + ramgate + flutter. Never set CLAUDE_CODE_DISABLE_BG_SHELL_PRESSURE_REAP.
- Max 2 agents, none during a build. Don't touch other processes. Delete nothing outside the repo.

## Gate 0 (last real runs)
pub get PASS | analyze PASS | test PASS 50/50 (legacy) | build web PASS (empty shell) |
build apk --debug NOT PASSED (killed: low RAM).
All of these ran BEFORE the foundation and games were written: every one must be rerun.

## Done (written and dart-formatted, never compiled, analyzed or tested by Flutter)
- Foundation lib/core, lib/ui, lib/app, test/support. Legacy in lib|test|tool/archive.
- 11 games: sudoku nonogram mines flow watersort parking sokoban arrows queens tango lightsout.
  Each has 5 levels + tutorial checked by tools/verify/<id>.py, engine, board, vignette, spec, tests.

## Not started (9)
kakuro bridges lightup pipes codebreaker untangle pegs blockfit laser

## Next
1. `tools/ramgate.sh`, then `tool/fl.sh pub add audioplayers` (feedback.dart imports it; nothing builds without it).
2. `tool/fl.sh analyze`, fix errors; `tool/fl.sh test -j 1`; look at docs/screens/.
3. Write the 9 games (pattern: any lib/games/<id>/; register with `python3 tool/gen_registry.py`).
4. App icon (ui/logo.dart), widget tests for navigation/unlock, store/listing.md, README, LEVEL_CATALOGUE.
5. `tools/ramgate.sh build`, web and debug APK builds (cd android && ./gradlew --stop first).

## Decisions
- Lead wrote games directly because ramgate blocked agents all session.
- CustomPainter art only. Gradle heap 1.5 GB, 1 worker, no daemon (android/gradle.properties).

## Last error
RAM: MemAvailable stayed 0.6-1.1 GB (other programs); the gate needs 1.8 GB (2.2 GB to build).
