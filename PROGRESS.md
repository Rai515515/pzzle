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
