# PZZLE state (resume from this file alone)

Branch: build/20-classics only. Brief: 20 games (list below), each tutorial + 5 hand-picked levels,
full offline shell, vector art. Contract: docs/CONTRACT.md. History: VERIFICATION_LOG.md.

## Rules in force
- Before every flutter build/test/analyze, gradle or agent: `tools/ramgate.sh [build]` (exit 75 = run again).
  `tool/fl.sh <args>` = lock + ramgate + flutter. Never set CLAUDE_CODE_DISABLE_BG_SHELL_PRESSURE_REAP.
- Max 2 agents, none during a build. Don't touch other processes. Delete nothing outside the repo.

## Gate 0 (last real runs)
pub get PASS (before new deps: rerun) | analyze PASS (before foundation rewrite: rerun) |
test PASS 50/50 (legacy) | build web PASS (empty shell) | build apk --debug NOT YET (killed: low RAM)

## Foundation
core/, ui/, app/ written; dart-format clean; NOT yet analyzed/tested by Flutter. audioplayers must be
added with `tool/fl.sh pub add audioplayers`. Legacy moved to lib|test|tool/archive.

## Games (coded / tutorial / levels / verified(py) / art / flutter-tested)
| game | c | t | l | v | a | f |
|---|---|---|---|---|---|---|
| sudoku | y | y | y | y | y | - |
| flow watersort sokoban nonogram lightsout queens | y | y | y | y | y | - |
| mines parking arrows tango kakuro bridges lightup pipes codebreaker untangle pegs blockfit laser | - | - | - | - | - | - |

## Decisions
- Lead writes games directly while ramgate blocks agents (writing costs no RAM).
- Art is CustomPainter only (no SVG package). Gradle heap 1.5 GB, 1 worker, no daemon.

## Last error
RAM: MemAvailable ~0.8-1.0 GB from other programs; gate needs 1.8/2.2 GB.

## Next
Write remaining games; whenever ramgate passes: pub add audioplayers, analyze, test, APK.
