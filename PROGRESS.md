# Progress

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
