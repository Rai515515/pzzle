# PZZLE M3.6 Correctness Report

**Audit date:** 2026-12-10  
**Repository:** `/home/rahul/pzzle`  
**Working branch:** `debug/m3-6-correctness`  
**Starting commit:** `4d016d6264398a05b2760c43b10627ec87d7711f` (`m3.5: audit and qualify game content`)  
**Scope:** Eight documented offline puzzle modes and all 240 stored level configurations. No remote operations performed.

## Executive summary

The repository contains all eight `PLAN.md` modes and 30 bundled configurations per mode. All eight direct-Dart generator verification commands pass 30/30. Pure Dart engine/solver/generator analysis passes. An independent engine-transition enumeration found valid minimum solutions and exact optimal action-sequence counts for 239/240 levels; Echo Steps level 30 has a verified par-12 solution but its independent count search hit a 5,000,000-state limit, so uniqueness/count is unknown. Multiple optimal solutions are common and are not treated as defects because the design does not require uniqueness.

The audit reproduced and corrected four gameplay/content implementation defects and one immutable-state issue: Tide simultaneous win/loss disagreement, mutable initial state collections in Tide/Migration, Crease fold cap mismatch, and an Inkblot stale UI selection index. Regression tests were added but cannot be executed in the current environment. Flutter analysis and tests are not established; Android APK/AAB builds and device play remain blocked by missing Flutter dependency setup, missing Android engine artifact, and offline DNS. Therefore this is a correctness investigation with promising engine and data evidence, not a claim of completed acceptance or release readiness.

## Project and design scope

`PLAN.md` is authoritative. Its eight modes are Tide, Echo Steps, Crease, Inkblot, Weight of Words, Migration, Lag, and Reverse Domino. Duel, Mirror Duo, Survival, Core Rush, own-clone, and friend-clone have no concrete design rules in that document and were not introduced. The product scope is Android, Flutter, portrait, offline, with no backend.

Project directories: `lib/core`, `lib/shell`, `lib/modes/<mode>`, `assets/levels`, `tool`, `test`, `android`. Each mode has an engine, board, adapter, solver/generator tooling, and JSON asset. Sources of evidence include `PLAN.md`, `PROGRESS.md`, mode engines in `lib/modes/*/*_engine.dart`, solver/generator scripts in `tool`, and `assets/levels/*.json`.

## Mode-by-mode findings

| Mode | Engine and verifier | Level count | Correctness observations |
|---|---|---:|---|
| Tide | `lib/modes/tide/tide_engine.dart`, `tool/tide_solver.dart` | 30 | Exit/water same-turn ordering was inconsistent with solver and shell; fixed win precedence. All levels solve, but all have zero crates, leaving the documented crate-height mechanic unused and internally contradictory. |
| Lag | `lib/modes/lag/lag_engine.dart`, `tool/lag_solver.dart` | 30 | Two-input delay, guard phase, and spike turn are modeled in state/search. Verifier passes; 30 levels have multiple optimal sequences. Flutter/gameplay differential execution remains untested. |
| Reverse Domino | `lib/modes/reverse_domino/reverse_domino_engine.dart`, `tool/reverse_domino_solver.dart` | 30 | Solver enumerates target source/type assignments and validates engine replay. All levels verify; sequence multiplicity includes placement order alternatives. Three-arm layout family remains a variety concern, not a proven correctness failure. |
| Crease | `lib/modes/crease/crease_engine.dart`, `tool/crease_solver.dart` | 30 | Generated `maxFolds` had been fixed at 8, violating PLAN’s `par + 2`; generator and deterministic data corrected. Every level verifies and stored caps now match. |
| Echo Steps | `lib/modes/echo_steps/echo_steps_engine.dart`, `tool/echo_steps_solver.dart` | 30 | Replaced direction pruning that omitted all blocked commands with one blocked-direction no-op representative; A* uses an admissible distance lower bound. All 30 verify; independent optimal count for ID 30 incomplete at 5m states. |
| Inkblot | `lib/modes/inkblot/inkblot_engine.dart`, `tool/inkblot_solver.dart` | 30 | Engine BFS search covers available drop placements. Board had a stale selected inventory index after consuming a drop; callback fixed. Regression widget test added, unexecuted. |
| Weight of Words | `lib/modes/weight_of_words/weight_of_words_engine.dart`, `tool/weight_of_words_solver.dart` | 30 | Word-assignment solver enumerates bundled dictionary candidates, but not generic input-state BFS. All verify against bundled word data. The asset dictionary’s breadth/source limitation remains from M3.5; repeating active-scale selection permits redundant longer sequences. |
| Migration | `lib/modes/migration/migration_engine.dart`, `tool/migration_solver.dart` | 30 | Delayed follower path search includes capped relevant history. Initial path was made immutable. Verifier passes. |

All per-level validation/search outcomes are recorded in `PZZLE_240_LEVEL_AUDIT.json`. No exact full-configuration duplicates were found within each mode (excluding id/par); a complete geometry-aware near-duplicate audit is not proven.

## Solver and multiple-solution conclusions

BFS modes return minimum action cost for their defined finite canonical states; Reverse Domino and Weight of Words use specialized enumerative solvers; Echo Steps uses A* and an admissible Manhattan lower bound. Additional algorithm details and guarantees/limits are in `PZZLE_SOLUTION_ANALYSIS.md`.

Exact optimal action-sequence counts were established on all levels except Echo Steps ID 30. Proven multiple-optimal cases: Lag 30, Reverse Domino 30, Crease 27, Inkblot 28, Weight of Words 17, Migration 19. Tide 30 and Echo Steps 29 have one optimal sequence in their enumerated model. One optimal sequence is not a proof that no longer valid path exists. Multiple sequences are not considered defects absent a documented uniqueness requirement.

Bundled solver transitions mostly call the same gameplay engine, ensuring shared rules but not independent differential assurance. An independent small Echo Steps BFS comparison was added; it could not be executed without Flutter test dependencies. No comprehensive generated-state differential suite has been run.

## Confirmed fixes

- Tide win takes precedence over drowning when the same action reaches exit and water rises above the cell. Test added.
- Tide initial crate set and Migration initial path are immutable snapshots. Tests added.
- Crease generated maximum folds now equals `par + 2`; asset regenerated and verifier passes.
- Inkblot board submits the index actually displayed after inventory shrink; widget regression added.
- Echo Steps solver retains a representative blocked action, preserving time advancement/no-op mechanics; independent BFS regression added.

The bug registry, reproduction summaries, and unresolved findings are in `PZZLE_BUG_REGISTRY.md`.

## Testing and builds

All 8 commands `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/<mode>_gen.dart --verify` passed and printed `Verified 30 <Mode> levels.`. Pure Dart command

`/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart analyze lib/modes/{tide,lag,reverse_domino,crease,echo_steps,inkblot,weight_of_words,migration}/*_engine.dart tool/*_solver.dart tool/*_gen.dart`

returned `No issues found!`; `git diff --check` passed.

Flutter checks did not establish project-wide health:
- `flutter analyze --no-pub` reported unresolved Flutter package imports because no package config was present; output included 1291 cascading issues.
- `flutter test --no-pub` exited before tests because no resolved `flutter_test`/`test` package exists.
- Debug APK and release appbundle builds could not fetch Flutter engine artifact `243fd893673d44defeb76ee3f6d310a5f386b419/android-arm-profile/linux-x64.zip`; DNS to storage.googleapis.com failed.
- No APK, device installation, emulator run, or end-to-end gameplay result is claimed.

Exact command outcomes are in `PZZLE_REGRESSION_TEST_REPORT.md`.

## Remaining blockers and readiness

**Correctness blockers:** Tide crate semantics/content mismatch; lack of executed Flutter regression suite; Echo Steps ID 30 solution-count search inconclusive; no comprehensive engine-vs-independent-model differential testing; malformed level robustness not established; no systematic near-duplicate/quality proof.

**Environment blockers:** Flutter package config/cache lacks required testing packages; Android engine artifacts absent and network unavailable; device/emulator not usable. These prevent Flutter test confirmation and actual application build/play verification.

No known reproduced critical puzzle-breaking defect remains in the source fixes, but acceptance cannot be declared while their tests are unexecuted and the crate design question remains unresolved.

## Acceptance status

- Eight engines inspected: yes, source-reviewed.
- 240 levels individually represented in machine audit: yes; assets pass schema/engine initialization and bundled generator verification.
- Solvability/par: 240/240 pass bundled verifiers; independent enumerator produced solutions, with Echo 30 count incomplete but solution/par verified by bundled solver.
- Multiple solutions investigated: yes; optimal action counts exact for 239/240, all-solution count not proven generally.
- Critical/high confirmed bugs: Tide simultaneous outcome corrected; no other reproduced critical/high engine defect found. Crate mechanic remains an unresolved design/content issue.
- Regression suite: authored for fixes, not executed.
- Android build and device play: not achieved.

This milestone is **not fully accepted** because verification and environment criteria remain open. See `PZZLE_SOLUTION_ANALYSIS.md`, `PZZLE_240_LEVEL_AUDIT.json`, `PZZLE_BUG_REGISTRY.md`, and `PZZLE_REGRESSION_TEST_REPORT.md` for detail.
