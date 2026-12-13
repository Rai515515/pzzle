# Progress

## Complete reconstruction — M0 technical inventory (2026-12-10)

Branch: `rebuild/20-distinct-games`, created from `main` at `a5cbefb3278280e4b0859381b3ef0bdf34e01e20`. The immutable reference branch `archive/pre-reconstruction-main-a5cbefb` points to the same commit. Main was not modified.

- [x] Inspect Git state/history, Flutter/Dart/Android stack, source architecture, all existing modes/tests/level assets, prior M3.6 reports, and available toolchain.
- [x] Write `RECONSTRUCTION_TECHNICAL_INVENTORY.md` before gameplay implementation.
- [x] Write deterministic distinct-system proposal in `GAME_MECHANICS_REFERENCE.md` and product structure in `GAME_DESIGN_DOCUMENT.md`.
- [x] Add the 20×5 target registry to `LEVEL_CATALOGUE.md`; distinguish planned content from implemented content.
- [x] Record actual current checks: Web release build passes; analyzer has 34 infos/warnings; Flutter tests cannot bind local test server socket; ADB daemon cannot bind port 5037.
- [ ] Author complete formal specs and solver witnesses before implementing each game’s levels.
- [ ] Implement the shared reconstruction shell and campaign registry.
- [ ] Implement game types in groups of five with five authored levels each.
- [ ] Complete interactive tutorials, original visual identities, asset/license registry, audio/haptics controls.
- [ ] Verify exactly 100 active levels, all game-specific solver checks, widget/integration tests, build gates and visual QA.

### M0 findings

- Current app has 8 old modes × 30 generated levels, dynamic `PuzzleMode`, generic shell and 30-word list. This collection is legacy and is not part of the target 100.
- Starting worktree was clean. Main points to `a5cbefb`; previous M3.6 commit is in its history and also remains reachable at `debug/m3-6-correctness`.
- Flutter 3.50.2 / Dart 3.14.2 and Android SDK 36.1.0 / Java 17 are installed. `shared_preferences ^2.5.6` is locked. Local `.dart_tool` exists.
- `flutter build web --release --no-pub` passed. `flutter analyze --no-pub` exited 1 for 34 infos/warnings (primarily upstream Material deprecation plus collection inference warnings). `flutter test --no-pub` did not execute tests because the sandbox denied loopback socket binding. No Android device runtime test is possible through ADB under the current port policy; Android build remains to be retested on this branch.
- Existing full old campaign remains recoverable from `archive/pre-reconstruction-main-a5cbefb`; active campaign retirement will happen only when the replacement registry is ready, so there is no gap or silent count inflation during staged work.

## M1 shared reconstruction foundation

- [x] Add a game-module contract with an explicit independent verifier and state-gated tutorial interface.
- [x] Add immutable campaign-level parsing with recursively frozen configurations and required objective/strategy/witness/hints/mechanic metadata.
- [x] Add immutable generic session model with action history, undo, reset, terminal guards, and independent witness verification hook.
- [x] Add campaign loader enforcing exactly five sequential level IDs and safe schema failures.
- [x] Add 100-level campaign audit runner enforcing 20 unique modules, five levels each, independent validation/witness replay, and duplicate-configuration checks.
- [x] Add distinct collection/campaign/session UI components with accessible labels, objective/par/difficulty, hint, undo, reset and failure explanation.
- [x] Add versioned campaign progress keys isolated from legacy 30-level progress and tutorial completion/disable/reset storage API.
- [ ] Integrate the new shell as the app’s entry experience after the first playable type exists; avoid an empty or fake collection screen.
- [x] Add campaign schema/session tests and run analyzer/build gates where possible.
- [ ] Add first type only after its five formal level specifications and intended solutions are recorded.

### M1 verification note

- `CampaignLevel` parsing and nested immutability passed a direct Dart smoke check.
- `flutter analyze --no-pub` finds no errors or warnings after new foundation work; 36 informational findings remain, mostly Flutter SDK Material library deprecation notices from legacy and new Flutter UI imports. Command still exits nonzero because the SDK treats infos as findings.
- Flutter tests remain unexecuted: the test runner cannot bind its loopback server socket in the sandbox. Authored tests are not counted as passing.
- Web build of the current main entrypoint passed before integration of the new shell; APK still fails for missing engine profile artifact and offline DNS. The new shell is type-checked by analyzer but not yet integrated into a launchable entrypoint.

## M1 checklist

### Shared shell
- [x] Inspect the repository, current state, and available toolchain.
- [x] Create the Android Flutter project, shared mode interface, asset loader, and persistent progress/settings store.
- [x] Build home, mode select, level select, game, win, help, undo/reset, and settings flows.
- [ ] Run shell tests, `flutter analyze`, `flutter test`, and `flutter build apk --debug`.

### Tide (`mode/tide`)
- [x] Implement the pure Dart engine, adapter, and board.
- [x] Generate 30 levels; `dart tool/tide_gen.dart --verify` passes with exact solver par.
- [ ] Run Tide tests and all Flutter checks; merge to `main` only when green.

### Lag (`mode/lag`)
- [x] Implement the pure Dart engine, adapter, and board.
- [x] Generate 30 levels; `dart tool/lag_gen.dart --verify` passes with exact solver par.
- [ ] Run Lag tests and all Flutter checks; merge to `main` only when green.

### Reverse Domino (`mode/reverse_domino`)
- [x] Implement the pure Dart engine, adapter, and board.
- [x] Generate 30 levels; `dart tool/reverse_domino_gen.dart --verify` passes with exact solver par.
- [ ] Run Reverse Domino tests and all Flutter checks; merge to `main` only when green.

### Final
- [ ] Pass `flutter analyze`, `flutter test`, `flutter build apk --debug`, and all three generator `--verify` commands on `main`.
- [ ] Merge mode branches to `main` and produce the debug APK.

## Done
- Added the shared dark Android shell, minSdk 23, offline local progress, settings toggles, eight mode tiles, and 1–3 star grading from best moves vs par. Modes beyond M1 are shown as coming soon.
- Added Tide, Lag, and Reverse Domino engines, boards, adapters, tests, deterministic generators, and 30 levels per mode.
- All three generator `--verify` commands pass. `dart analyze` passes for all pure Dart engines and generator/solver tools. A direct engine smoke check passed for movement, delayed input, and domino falling.
- Committed the shell and each mode separately. Branches are `mode/tide`, `mode/lag`, and `mode/reverse_domino`; the mode branches are sequential and cumulative.

## Left
- Complete Flutter analysis and test runs, build the debug APK, then merge each mode branch to `main` after the required gates pass.
- Push to a remote only when network access is available and authorized. This task explicitly requires offline work, so no remote operation was attempted.

## Issues
- The local Pub cache is incomplete. `flutter pub get --offline` could not resolve the Flutter SDK's `vector_math` dependency; with `flutter_test` enabled it also reported missing `leak_tracker_flutter_testing`/`test_api` cache data. There is no package graph for full Flutter analysis or tests.
- `flutter build apk --no-pub --debug` could not find the cached Android profile engine artifact and tried to fetch `android-arm-profile/linux-x64.zip` from `storage.googleapis.com`. Network access is disabled, so no APK was produced.
- The local Git checkout has no author identity configured. Commits use a per-command `Codex <codex@local>` identity; global Git settings were left untouched.

## Decisions
- Keep unimplemented M2/M3 modes visible as unavailable tiles until their milestone.
- Store preferences with Android's built-in `SharedPreferences` over a small method channel. The allowed Dart `shared_preferences` plugin is absent from the offline cache.
- Reverse Domino split pieces push their forward cell and both perpendicular neighbors away from the split piece, in those directions, to resolve the unspecified side-push direction.
- Mode work stays on separate cumulative mode branches and is not merged to `main` while the required checks are blocked.

## M2/M3 full-content execution checklist (2026-12-09)

### Scope reconciliation
- [x] Preserve original eight documented modes: Tide, Echo Steps, Crease, Inkblot, Weight of Words, Migration, Lag, Reverse Domino.
- [x] Record that Duel, Mirror Duo, Survival, Core Rush, own-clone, and friend-clone mechanics are not recoverable from the repository's original design; do not invent network/multiplayer rules under the offline scope.
- [x] Keep this work on the current feature branch as a clear implementation series; preserve existing mode data.

### New puzzle modes
- [x] Echo Steps: pure engine, board/adapter, solver/generator, 30-level collection, rules and edge tests authored.
- [x] Crease: pure engine, board/adapter, solver/generator, 30-level collection, rules and edge tests authored.
- [x] Inkblot: pure engine, board/adapter, solver/generator, 30-level collection, rules and edge tests authored.
- [x] Weight of Words: pure engine, board/adapter, solver/generator, bundled dictionary/30-level collection, rules and edge tests authored.
- [x] Migration: pure engine, board/adapter, solver/generator, 30-level collection, rules and edge tests authored.
- [x] Integrate all eight documented modes into app registry.

### Completion content and QA
- [x] Add interactive game/mode tutorials according to M4's per-mode three-level plan.
- [x] Add unit tests for new engine rules, level verification, mode registration, and progress-store behavior.
- [ ] Add full gameplay UI tests for restart, progression/unlock, persistence, and completion flows.
- [ ] Run full Flutter analyze/tests/debug APK and device play when the offline SDK artifacts permit.
- [ ] Produce `PZZLE_M2_COMPLETION_REPORT.md` with scope gaps, evidence, and remaining release blockers.

## M2/M3 execution update (2026-12-10)

### Done
- Implemented all five missing modes from `PLAN.md`: Echo Steps, Crease, Inkblot, Weight of Words, and Migration. Added boards/adapters and registered all eight documented modes in `lib/main.dart`.
- Added deterministic generators/solvers and 30 bundled levels per documented mode. All 240 assets are distinct by full puzzle configuration. Difficulty is ordered or sampled across exact solver-par ranges; the new M1 collections replace repeated corridor/target layouts.
- Added an interactive three-level tutorial flow for each mode using playable campaign puzzles and per-step tips.
- Added level/engine test files for new mechanics plus registry and progress-store tests. Added a terminal loss state for a failed one-time Reverse Domino push.
- All eight `dart tool/<mode>_gen.dart --verify` commands passed on 2026-12-10. Pure Dart analysis of all eight engines and tools passed. All eight generators reproduced byte-identical assets on rerun. Direct Dart smoke checks passed for the five new engines.

### Left
- Run Flutter widget/unit tests and full Flutter analysis once Flutter package resolution is restored; no package config is present and `flutter test --no-pub` cannot locate `flutter_test`.
- Produce and launch an Android debug APK; the SDK lacks the `android-arm-profile/linux-x64` artifact and network DNS is unavailable.
- Add gameplay UI tests for app navigation, unlock/restart, native persistence, tutorial completion, and board input.
- Perform Android device playtesting, level-quality playtesting, and release signing/metadata work.

### Issues and decisions
- The original `PLAN.md` specifies eight single-player offline modes. Duel, Mirror Duo, Survival, Core Rush, own-clone, and friend-clone have no source mechanics or historical design evidence in this repository. They remain unresolved scope references; no online or invented rules were added.
- The specified ENABLE dictionary file was missing and cannot be fetched offline. `assets/words.txt` is a small curated in-project word list (30 words); Weight of Words is playable and deterministic, but dictionary breadth/source equivalence to ENABLE is not achieved.
- Existing Tide generation now uses unique self-avoiding height paths; existing Lag generation uses distinct spike paths and introduces guards in later levels; Reverse Domino varies the arm lengths of one repeated three-arm topology. The configurations are structurally distinct, but their mechanical variety is limited. Human playtesting is still needed to judge challenge quality and mechanic teaching.
- Flutter widget/build verification remains blocked by the known local SDK/package cache limitation. `flutter analyze --no-pub` reports unresolved package imports, `flutter test --no-pub` exits before tests because no package configuration is available, and debug APK build attempts an unavailable network download.

## M3.5 QA execution checklist (2026-12-10)

- [x] Re-read the authoritative plan, current progress, M2 report, source tree, generators, level assets, and Android build configuration.
- [x] Re-run all eight generator `--verify` commands and audit level count, structural uniqueness, and mechanic coverage.
- [x] Inspect offline Flutter dependency resolution, SDK/Android SDK availability, ADB, emulator presence, and actual test/build feasibility.
- [x] Record level-by-level quality findings and document all weak level IDs with reasons in `PZZLE_LEVEL_QUALITY_REPORT.md`.
- [x] Fix verified input defect: `GameScreen` swipe handling uses accumulated drag direction rather than force-unwrapped fling velocity.
- [x] Run feasible static checks and direct level-load verification; record blocked Flutter tests and Android builds exactly.
- [x] Produce `PZZLE_M3_5_QA_REPORT.md`, `PZZLE_LEVEL_QUALITY_REPORT.md`, and `PZZLE_RELEASE_READINESS.md`.

### M3.5 findings
- All eight generator verifiers pass (30 levels each); normalized asset fingerprints show 240 unique configurations; pure engine construction accepts all 240.
- Independently invoked all eight generator functions in memory; each reproduced its stored collection byte-for-byte after JSON encoding.
- Pure Dart tool analysis and formatting pass. Flutter offline dependency resolution is blocked by missing cached `leak_tracker_flutter_testing`; test/analyze cannot run with no package config.
- Debug APK and release AAB builds are blocked by unavailable Flutter Android engine artifact and offline DNS. ADB cannot bind port 5037 and no emulator exists; no device test occurred.
- Level audit found systematic repetition and missing Tide crate content. No content was regenerated because changing the Tide crate rule would require resolving contradictory original wording; reports list weak IDs and next steps.
- Sound/haptics settings are stored but have no corresponding feedback. Release signing currently uses debug signing.

## M3.6 correctness audit checklist (2026-12-10)

Branch: `debug/m3-6-correctness`, created from the clean M3.5 commit `4d016d6`.

- [x] Audit all eight engines, adapters, input boards, solvers, generators, tests, and 240 JSON records against `PLAN.md`.
- [x] Establish solver guarantees and independently enumerate optimal solution sequences with explicit completeness status.
- [x] Compare solution transitions against actual engines and add a bounded independent Echo Steps BFS comparison.
- [x] Produce machine-readable per-level results including validity, solution status/count, par, mechanic use, exact duplicates, and defects.
- [x] Reproduce confirmed defects, add regression tests, fix root causes, and preserve intended alternatives/rules.
- [x] Run all feasible generator verifiers, pure Dart formatting/analyzer checks, Flutter checks, and builds; record environment blocks.
- [x] Produce `PZZLE_M3_6_CORRECTNESS_REPORT.md`, `PZZLE_SOLUTION_ANALYSIS.md`, `PZZLE_240_LEVEL_AUDIT.json`, `PZZLE_BUG_REGISTRY.md`, and `PZZLE_REGRESSION_TEST_REPORT.md`.

### M3.6 findings, fixes and limitations
- All 8 direct Dart generator verifiers passed 30/30. Direct execution used `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart`; `dart run` invoked Flutter cache setup/pub and failed because the Flutter cache was concurrently initialized and network access is unavailable.
- Independent enumeration established optimal action-sequence counts for all levels except Echo Steps 30, whose count enumeration reached a 5,000,000-state limit. Echo's bundled A* solver found par 12; its count remains explicitly inconclusive. Other solvers passed their asset verifiers.
- Fixed Tide simultaneous exit/water loss (win takes precedence, consistent with shell win-first handling), immutable initial crate sets, and documented the unresolved unreachable crate-bonus design contradiction; no Tide level uses crates.
- Fixed Crease generated `maxFolds` to `par + 2` and regenerated its deterministic asset; all 30 levels verify.
- Fixed Inkblot's visible selected drop index drifting out of bounds after inventory shrink; added widget regression test (not runnable without Flutter package config).
- Made Migration initial path immutable; added tests. Echo solver now keeps one blocked-direction no-op representative and uses A* with admissible Manhattan lower bound; added a small independent full-action BFS parity test.
- Flutter analyze/test/build results remain environment-blocked; exact failures are in the M3.6 reports. No APK or device test is claimed.

### M3.6 decisions
- Tide win takes precedence when reaching E and water rises on that same turn. This follows the app's existing win-before-loss branch and avoids a state being simultaneously won/lost; the original prose does not explicitly resolve this simultaneous event.
- Do not invent a crate standing/pushing rule: with ordinary Sokoban push semantics, player and crate cannot occupy the same cell. This design contradiction remains a content/rules gap.
