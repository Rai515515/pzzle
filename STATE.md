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
- Foundation lib/core, lib/ui, lib/app, test/support. Legacy in lib|test|tool/archive, docs/archive.
- All 20 games: 5 levels + tutorial checked by tools/verify/<id>.py, engine, board, vignette, spec, tests.
- test/app_test.dart (navigation, unlock, persistence, tutorial), icons, store/listing.md, README,
  LEVEL_CATALOGUE.md.

| game | coded | tutorial | 5 levels (python) | flutter verified |
|---|---|---|---|---|
| sudoku | yes | yes | yes | NO |
| nonogram | yes | yes | yes | NO |
| mines | yes | yes | yes | NO |
| flow | yes | yes | yes | NO |
| watersort | yes | yes | yes | NO |
| parking | yes | yes | yes | NO |
| sokoban | yes | yes | yes | NO |
| arrows | yes | yes | yes | NO |
| queens | yes | yes | yes | NO |
| tango | yes | yes | yes | NO |
| kakuro | yes | yes | yes | NO |
| bridges | yes | yes | yes | NO |
| lightup | yes | yes | yes | NO |
| lightsout | yes | yes | yes | NO |
| pipes | yes | yes | yes | NO |
| codebreaker | yes | yes | yes | NO |
| untangle | yes | yes | yes | NO |
| pegs | yes | yes | yes | NO |
| blockfit | yes | yes | yes | NO |
| laser | yes | yes | yes | NO |

## Next
1. `tools/ramgate.sh` until 0, then `tool/fl.sh pub add audioplayers` (feedback.dart imports it; nothing builds without it).
2. `tool/fl.sh analyze`, fix errors; `tool/fl.sh test -j 1`; look at docs/screens/.
3. PROGRESS.md, CLAUDE_PROJECT_HANDOFF_AUDIT.md.
4. `tools/ramgate.sh build`, web and debug APK builds (cd android && ./gradlew --stop first), then release APK.

## Decisions
- Lead wrote games directly because ramgate blocked agents all session.
- CustomPainter art only. Gradle heap 1.5 GB, 1 worker, no daemon (android/gradle.properties).
- Code Breaker par = guesses used by a consistent-code solver, not a proven optimum.
- Block Fit final tray is 6x5 (6x6 rotating had no uniquely solvable cut found).

## Last error
RAM: MemAvailable stayed 0.6-1.1 GB (other programs); the gate needs 1.8 GB (2.2 GB to build).
