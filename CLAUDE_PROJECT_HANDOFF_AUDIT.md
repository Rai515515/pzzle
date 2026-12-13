# Handoff audit (2026-12-13)

Read STATE.md first, then docs/CONTRACT.md.

## Evidence
| Claim | Evidence |
|---|---|
| Levels solvable | tools/verify/<id>.py (independent of the Dart engines), run in CI |
| Dart agrees with verifiers | test/games/<id>/crosscheck_test.dart |
| Tutorials work by touch | test/tutorials_test.dart |
| Navigation, unlock, save | test/app_test.dart |
| Screens render | docs/screens/ (rendered by the tests, not a device) |

## Limits
- "unique" and "optimal" are proven; difficulty progression and level titles are design judgement.
- Code Breaker par is what a consistent-guess solver needs, not a proven optimum.
- Block Fit's last tray is 6x5.
- Release APK is signed with the debug key: fine for sideloading, not for a store.
- The CI debug key differs from the laptop's, so uninstall an older Pzzle before installing.
- No real-device check of touch, sound or haptics.
- Gate 0 ran on GitHub because the laptop never had the free RAM; it has not passed locally.
- assets/archive is still bundled because the archived tests use it; drop both to shrink the APK.
- Root-level PZZLE_*.md and other older reports describe the earlier app, not this one.

## Running the gate
Push to build/20-classics (.github/workflows/gate0.yml), or locally `tool/fl.sh <args>`.
