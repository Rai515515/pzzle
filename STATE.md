# PZZLE state (resume from this file alone)

Branch: build/20-classics only. Brief: 20 games (list below), each tutorial + 5 hand-picked levels,
full offline shell, vector art. Contract: docs/CONTRACT.md. History: VERIFICATION_LOG.md.

## Rules in force
- Gate 0 runs on GitHub (.github/workflows/gate0.yml) on every push to this branch.
- Local flutter commands only through `tool/fl.sh` (waits for free RAM). Don't touch other processes.

## Gate 0 (run 49138731799, all PASS)
pub get | analyze: no issues | test: 487 passed | build web | build apk --debug | build apk --release

## Games
| game | coded | tutorial | 5 levels | tests pass |
|---|---|---|---|---|
| sudoku | yes | yes | yes | yes |
| nonogram | yes | yes | yes | yes |
| mines | yes | yes | yes | yes |
| flow | yes | yes | yes | yes |
| watersort | yes | yes | yes | yes |
| parking | yes | yes | yes | yes |
| sokoban | yes | yes | yes | yes |
| arrows | yes | yes | yes | yes |
| queens | yes | yes | yes | yes |
| tango | yes | yes | yes | yes |
| kakuro | yes | yes | yes | yes |
| bridges | yes | yes | yes | yes |
| lightup | yes | yes | yes | yes |
| lightsout | yes | yes | yes | yes |
| pipes | yes | yes | yes | yes |
| codebreaker | yes | yes | yes | yes |
| untangle | yes | yes | yes | yes |
| pegs | yes | yes | yes | yes |
| blockfit | yes | yes | yes | yes |
| laser | yes | yes | yes | yes |

## Next
Owner to try the APK on a phone. Optional: difficulty playtest, remove archive assets, store signing.

## Decisions
- Gate 0 moved to GitHub Actions: the laptop stayed under the 1.8 GB RAM gate (owner approved).
- Lead wrote games directly because ramgate blocked agents.
- Code Breaker par = consistent-guess solver. Block Fit final tray 6x5.

## Last error
None.
