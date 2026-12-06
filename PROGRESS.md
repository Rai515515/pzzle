# Progress

## M1 checklist

### Shared shell (main)
- [ ] Inspect repository state and available Flutter/Android toolchain.
- [ ] Create the Flutter Android project structure and shared core interfaces, level loading, and local progress storage.
- [ ] Build home, mode select, level select, game, win, help, undo/reset, and settings flows.
- [ ] Add core and shell tests; run `flutter analyze`, `flutter test`, and `flutter build apk --debug`.

### Tide (`mode/tide`)
- [ ] Implement a pure Dart Tide engine, adapter, and board.
- [ ] Create seeded level generator/solver and 30 solver-verified levels.
- [ ] Add engine and level tests; run all required checks and merge only when green.

### Lag (`mode/lag`)
- [ ] Implement a pure Dart Lag engine, adapter, and board.
- [ ] Create seeded level generator/solver and 30 solver-verified levels.
- [ ] Add engine and level tests; run all required checks and merge only when green.

### Reverse Domino (`mode/reverse_domino`)
- [ ] Implement a pure Dart Reverse Domino engine, adapter, and board.
- [ ] Create seeded level generator/solver and 30 solver-verified levels.
- [ ] Add engine and level tests; run all required checks and merge only when green.

### Final
- [ ] Run `flutter analyze`, `flutter test`, `flutter build apk --debug`, and all three generator `--verify` commands on `main`.
- [ ] Update Done / Left / Issues / Decisions, commit all work, and report the APK path.

## Done
- Read `AGENTS.md`, `PLAN.md`, and `README.md`.
- Confirmed the checkout contains no Flutter project files yet.

## Left
- All M1 implementation and verification.

## Issues
- The local pub cache is incomplete. `flutter pub get --offline` cannot resolve Flutter SDK dependencies (`vector_math`) and, with tests enabled, is also missing `leak_tracker_flutter_testing`/`test_api` metadata. Flutter analyze/test cannot resolve a package graph without it.
- `flutter build apk --no-pub --debug` cannot download the missing Android profile engine artifact (`243fd893.../android-arm-profile/linux-x64.zip`) because this checkout must remain offline. No debug APK was produced.
- The task's offline instruction precludes remotes and pushes. Changes remain on an isolated work branch and have not been merged to `main` because the required gates are not green.

## Decisions
- Keep the work on isolated branch `work/m1-offline` with four ordered commits (shell, Tide, Lag, Reverse Domino), the clear commit series allowed by `AGENTS.md`; leave it unmerged while required Flutter checks are unavailable.
- The plan specifies eight mode tiles while M1 implements only three modes. Unimplemented modes will appear as unavailable placeholders until their milestone.
- Store progress with Android's built-in `SharedPreferences` through a small method channel. `shared_preferences` is absent from the offline package cache, so adding the allowed plugin would prevent local dependency resolution.
- Reverse Domino split pieces push their forward cell and the two perpendicular cells away from the split piece, each in that push direction. This resolves the plan's ambiguous side push direction.
- The local Git checkout has no author identity configured. Use a per-command `Codex <codex@local>` author for the requested local commit series without changing the user's global Git settings.
