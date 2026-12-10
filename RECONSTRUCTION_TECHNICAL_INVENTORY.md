# PZZLE Reconstruction — M0 Technical Inventory

**Repository:** `/home/rahul/pzzle`  
**Inventory date:** 2026-12-10  
**Starting commit:** `a5cbefb3278280e4b0859381b3ef0bdf34e01e20` (`deploy: commit prebuilt Flutter web`)  
**Development branch:** `rebuild/20-distinct-games`  
**Archive reference:** `archive/pre-reconstruction-main-a5cbefb` (same starting commit)  
**Starting worktree:** clean.

## Current architecture and stack

- Flutter 3.50.2 stable, framework revision `7ba05ddf9b`; Dart 3.14.2; Java 17. Android SDK 36.1.0.
- Flutter/Dart application, currently Android + Web configured. Android app ID `com.rai515515.pzzle`, minSdk 23, portrait orientation; package version `1.0.0+1`.
- Dependencies: Flutter SDK and `shared_preferences ^2.5.6`; `flutter_test` for tests. Current package lock and `.dart_tool/package_config.json` exist locally. Do not change versions without a demonstrated need.
- App entry/registry: `lib/main.dart`, `lib/core/mode_registry.dart`. Shared shell: `lib/shell/{home_screen,mode_select_screen,level_select_screen,game_screen,settings_screen,tutorial_screen,theme}.dart`.
- Existing extension interface: `lib/core/puzzle_mode.dart` uses dynamic state/input and combines engine adapter and Flutter board rendering. `LevelLoader` reads JSON from `assets/levels/<mode>.json`. `ProgressStore` uses `shared_preferences` for Web and an Android method channel for native storage.
- Existing per-mode layout is `lib/modes/<mode>/{*_engine,*_mode,*_board}.dart`; solver/generator scripts are in `tool/`; tests are in `test/`.

## Existing implementation inventory

Eight modes are registered: Tide, Echo Steps, Crease, Inkblot, Weight of Words, Migration, Lag, Reverse Domino. There are eight JSON files in `assets/levels/`, each containing 30 prior campaign levels (240 total); `assets/words.txt` has 30 lines. These campaigns are legacy material and are not the target 100-level campaign. Old source and assets remain recoverable from the archive branch and audit history. No code or level asset has yet been retired on the development branch.

All existing modes have a pure Dart engine, Flutter board/adapter, solver, seeded generator, and authored tests. The M3.6 reports document verified defects/fixes and limits. The most relevant limitations are the old campaigns’ repetitive structures, lack of human playtesting, Tide’s unused/ambiguous crate rule, the narrow word corpus, and prior environment-blocked app testing. Existing mechanics may be reused selectively after review; their old levels must not count toward the new 100.

## Current local verification evidence

Commands run during this inventory:

- `/home/rahul/dev/flutter/bin/flutter analyze --no-pub` — exits 1 with 34 infos/warnings, chiefly Flutter Material API deprecation notices and collection type inference warnings. No red errors were listed. Analyzer cleanliness is not met.
- `/home/rahul/dev/flutter/bin/flutter test --no-pub` — unable to start tests because the sandbox disallows test-server socket binding (`127.0.0.1`, `Operation not permitted`). This is an execution-environment failure; zero tests completed.
- `/home/rahul/dev/flutter/bin/flutter build web --release --no-pub` — PASS; generated `build/web`. Chrome is not installed, so browser runtime interaction remains unverified.
- `flutter doctor -v` — Android SDK/Java toolchain recognized; device check fails because ADB daemon cannot bind TCP port 5037 (`Operation not permitted`). No device/emulator gameplay is available.
- Flutter doctor network checks fail DNS for pub.dev, storage.googleapis.com, maven.google.com, GitHub, and CocoaPods. Android profile artifact previously missing. Android APK has not yet been re-attempted in this branch; do not infer a build result from the Web build.

The current `build/`, `.dart_tool/`, and `dist/` files are existing/generated artifacts; they are excluded from source inventory and are not used as game content evidence.

## Risks and design decisions for reconstruction

1. The requested 20 types are individually distinct in simulation/action model, not 20 skins around grid walking. Formal state, actions, success rules, edge cases, and independent verifier plans are defined in `GAME_MECHANICS_REFERENCE.md`.
2. Each type will have exactly five authored campaign definitions. The active level registry will expose 100 total IDs only after all 20 collections are implemented. Legacy 240 data remains on the archive branch and is excluded from active selection/catalogue.
3. No network asset loading or new dependency is required for the proposed art direction. Custom Flutter Canvas/vector painters and deterministic animation derive visuals from engine states. This provides original local art without unresolved redistribution licensing. Any later external/generated asset must receive a source/license record.
4. Sound/haptics settings must have real behavior. The initial implementation uses platform-supported feedback behind user controls; any music feature that cannot be supplied with legally redistributable local audio will be omitted and reported rather than represented by a dead control.
5. An independent verifier must not simply call the gameplay transition as its only model. Each puzzle family receives a second check appropriate to its model (e.g. graph connectivity, exact-cover enumeration, bounded state search, arithmetic/flow simulation) and solution replay through the engine.
6. Visual QA needs screenshots. Without a browser/device in this sandbox, widget-level rendering tests can cover layouts and semantics, but final cross-device screenshot QA remains pending.

## Proposed architecture

- Keep one Flutter shell for home, 20-game collection, five-level campaign map, session, settings, progress, hints, and tutorial state.
- Replace the dynamic ad hoc mode contract with a typed-at-boundary game definition interface: stable game ID, five typed level specifications, state initializer, legal actions, immutable reducer, goal/failure predicates, par definition, board widget/renderer, hint provider, and independent verifier adapter.
- Each game owns its rules and board visuals. Shared shell owns navigation, history (undo), reset from immutable initial state, completion recording, accessibility controls, tutorial event gating, settings, and level unlocks.
- Store authored puzzle specs in structured bundled files under `assets/campaigns/<game_id>.json`; include title, objective copy, initial state, action limits/resources, par, contextual hints, solution witness, and mechanic tags. Runtime schema validation rejects malformed assets with a recoverable error screen.
- Implement custom painter/vector game boards and separate colour/shape cues; avoid a universal generic grid for non-grid types. Engine transitions remain the only source of truth for animations and UI state.
- Add a campaign validator that requires exactly 20 stable IDs × 5 unique level IDs, replayable solutions, valid par, explicit objectives, and the expected game-specific mechanic tags.

## M0 completion checklist

- [x] Inspect current repository state, branches/history, stack, source, tests, assets and prior M3.6 reports.
- [x] Create archive reference and dedicated development branch.
- [x] Run currently feasible analysis/test/build checks and record actual results.
- [x] Record initial inventory and proposed maintainable architecture.
- [x] Specify deterministic, distinct mechanics for all requested game types.
- [ ] Create complete individual specs for the 100 campaign puzzles and verify their solution witnesses (implementation milestones).
- [ ] Implement and validate the shared shell and first game collection.
