# PZZLE M3.5 Quality Assurance Report

**Audit date:** 2026-12-10
**Project:** `/home/rahul/pzzle`
**Current branch / HEAD:** `mode/reverse_domino` / `e3b2eaf55fc49f7b11967401c7c30449d9c1f743`
**Overall status:** Original eight-mode content is implemented in the worktree and solver-verified. The game is **not acceptance-verified or release-ready**: Flutter dependency resolution, tests, APK production, and Android play were blocked. Static quality inspection found significant repetitive/under-mechanized level collections.

## Executive summary

The repository contains the eight modes specified by `PLAN.md`, eight 30-record level files, pure Dart engines, Flutter mode adapters/boards, a shared shell, three-step playable tutorial flows, generators, solvers, and authored engine/widget tests. Independent checks in this audit confirmed 240 distinct configurations (fingerprint excludes IDs/par), 240 successful bundled solver checks with exact stored par, and successful instantiation of every record through its engine.

The M2 claims are therefore partly confirmed. They establish implemented source and internal solver-model validity, not a complete product. The test suite could not start. Neither an APK nor a device session exists. Most solvers use the gameplay engine itself as their transition model, so verification is not independent against a second implementation. Static review also found weak collections: Tide never uses crates; Echo Steps and Lag are single-corridor maps; Reverse Domino repeats one three-arm template; Inkblot has only two/three drops; Weight of Words uses a 30-word hand-curated list. See [PZZLE_LEVEL_QUALITY_REPORT.md](PZZLE_LEVEL_QUALITY_REPORT.md).

One code defect was fixed during this milestone: `GameScreen` no longer force-unwraps swipe fling velocity; it uses accumulated drag displacement, so a recognized slow drag cannot fail solely because no fling velocity was reported. Flutter-level regression tests could not be run.

## Status definitions

- **Verified:** directly checked by a command or source/asset inspection in this audit.
- **Implemented, untested:** present in source, but no runtime/test evidence.
- **Partially functional:** some capability exists; meaningful product requirements are missing.
- **Blocked:** could not be checked because the current environment lacks dependencies/artifacts/runtime access.
- **Missing:** no implementation found.

## Original scope and mode inventory

`PLAN.md` is the authoritative design. It defines an offline Android puzzle game with eight modes. The request’s later references to Duel, Mirror Duo, Survival, Core Rush, clone challenges, and a generic tutorial are not described in this original spec or available Git history. The tutorial is onboarding rather than a ninth mode. Multiplayer/challenge names have no recoverable mechanics and are not counted as delivered modes.

| Mode | Implementation evidence | Levels / generation | Current status |
|---|---|---|---|
| Tide | `lib/modes/tide/{tide_engine,tide_mode,tide_board}.dart` | `assets/levels/tide.json`, 30; seeded route generator | Implemented; solver-verified. **Crate mechanic absent from every level**, and crate/standing-height wording has a rule ambiguity. |
| Echo Steps | `lib/modes/echo_steps/` | 30; corridor generator | Implemented; verifier passes. One-row corridors; limited route variation. |
| Crease | `lib/modes/crease/` | 30; seeded marker placement and solver filtering | Implemented; verifier passes. Difficulty is solver-fold count; randomized sparse layouts untested by humans. |
| Inkblot | `lib/modes/inkblot/` | 30; seeded wall/splash generation | Implemented; verifier passes. Two or three drops per level; weak decision depth. |
| Weight of Words | `lib/modes/weight_of_words/` | 30; word-derived configurations | Implemented; verifier passes under `assets/words.txt` (30 words). The planned ENABLE-equivalent dictionary is not present. |
| Migration | `lib/modes/migration/` | 30; seeded walks produce target formations | Implemented; verifier passes. Exact repeated target formations at levels 1/2 and 4/5; random-walk quality is not curated. |
| Lag | `lib/modes/lag/` | 30; seeded single-route mazes, later guard levels | Implemented; verifier passes. No route choices; guards only patrol two cells. |
| Reverse Domino | `lib/modes/reverse_domino/` | 30; deterministic arm-length variants | Implemented; verifier passes. Repeated three-arm target topology. |

**Implemented in source:** 8/8 documented modes.
**Mode-level runtime acceptance verified:** 0/8; no Flutter test or actual application session ran.
**Additional multiplayer/challenge modes:** missing and unresolved against original design evidence.

## Gameplay integration and mechanics

The app entry point `lib/main.dart` registers the eight modes. The shared flow is Home → mode select → level select → `GameScreen`; level selection unlocks level 1 and levels after a prior solved level. The gameplay screen exposes moves/par, Undo, Reset and Help, plus Lag Wait, Echo Steps End run, and Migration Land. Other mode-specific actions are presented by their boards. Progress is routed through `ProgressStore` and the Android method channel in `android/app/src/main/kotlin/com/rai515515/pzzle/MainActivity.kt`.

| Area | Assessment | Evidence / limitation |
|---|---|---|
| Core mechanics | Implemented, internally solver-verified | `lib/modes/<mode>/*_engine.dart`; pure Dart generator verifiers pass. Most solver transitions call the same engine, so this is not independent differential verification. |
| Invalid player actions | Partially verified | Engines generally reject invalid directions/bounds and terminal moves; authored unit tests exist but were not executable. Input schemas for loaded JSON are not centrally validated. |
| Undo/reset | Implemented, untested in Flutter | `GameScreen` stores previous immutable states and reloads the level. Widget tests exist, but no Flutter test ran. |
| Win/loss | Implemented in source, untested in app | Shared modal invokes persistence on win; generic loss dialog resets. No complete mode was played. |
| Progress/unlock | Implemented, untested in app | `LevelSelectScreen` unlocks sequentially and `ProgressStore` records best moves. Native persistence path not exercised. |
| All assets load | Verified at engine-constructor level | A direct Dart check loaded and instantiated all 240 configurations. Flutter `rootBundle` asset packaging was not exercised. |
| Save/load | Partially functional in source | Native Android preferences method channel is present; no device test. In-memory fallback exists only for missing plugin. |
| Tutorial | Implemented but untested and content-inaccurate in places | `lib/shell/tutorial_screen.dart` opens campaign levels 1–3. Tide tutorial tip refers to crates although those levels contain none; lessons are not tailored to demonstrated mechanic changes. |

### Engine and solver agreement

The shipped generators ran the following checks successfully:

- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/tide_gen.dart --verify` → `Verified 30 Tide levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/echo_steps_gen.dart --verify` → `Verified 30 Echo Steps levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/crease_gen.dart --verify` → `Verified 30 Crease levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/inkblot_gen.dart --verify` → `Verified 30 Inkblot levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/weight_of_words_gen.dart --verify` → `Verified 30 Weight of Words levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/migration_gen.dart --verify` → `Verified 30 Migration levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/lag_gen.dart --verify` → `Verified 30 Lag levels.`
- `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/reverse_domino_gen.dart --verify` → `Verified 30 Reverse Domino levels.`

All eight exit codes were 0. These verify 240 solvable assets and exact par against bundled solvers. Tide, Lag, Echo Steps, Crease, Inkblot, Migration, and Reverse Domino solvers reuse their gameplay engines; a defect shared by engine and solver could pass. Weight of Words does a combinatorial dictionary/mass search and gameplay checks actual tile use, but the dictionary itself is limited. No separate reference simulator or broad differential test was run. Edge-case unit tests exist but remain unrun.

## Level and content QA

Independent structural normalization excluding `id` and `par` reported 30 unique configurations per file. All eight collections total 240 unique configurations. A pure Dart smoke script instantiated all records through the corresponding engine and printed:

```text
Loaded 240 level configurations through their pure Dart engines.
```

Uniqueness does not imply variety. Identified weak IDs and reasons are itemized in [PZZLE_LEVEL_QUALITY_REPORT.md](PZZLE_LEVEL_QUALITY_REPORT.md). Notable evidence:

- Tide assets contain **zero `C` cells**; the signature crate mechanic is not in the campaign.
- Echo Steps levels are all 3 rows high; only their center row is traversable.
- Reverse Domino uses the same central split plus three straight arms in all 30 levels.
- Migration has identical target formations at IDs 1/2 and IDs 4/5.
- Inkblot IDs 1 and 27 have no walls; all levels use only 2–3 drops.
- Weight of Words has 30 lexicon entries and every authored challenge is derived from one or two known source words.

## UI/UX assessment

Visual/runtime review is **blocked** because the application could not be built or launched. Source-only classification:

| Component | Classification | Evidence / notes |
|---|---|---|
| Home | Implemented, needs polish | Play, Tutorials, Settings and offline label in `lib/shell/home_screen.dart`; no running visual review. |
| Mode selection | Implemented, needs polish | Eight registered tiles and solved counts in `mode_select_screen.dart`; no device-size test. |
| Level selection | Functional, needs polish | 5-column grid and sequential lock in `level_select_screen.dart`; responsive behavior untested. |
| Gameplay | Functional, needs polish | Shared shell and mode boards. Drag velocity handling fixed; no actual touch testing. Large/long boards may be hard to fit. |
| Help | Implemented, untested | Rules text dialog in `GameScreen`. |
| Undo / Reset | Implemented, untested | Shared action row; undo button is not disabled when stack is empty, though engine ignores empty undo. |
| Win/loss | Implemented, untested | Shared dialogs. Last-level button still says “Next level” but returns to level list. |
| Tutorials | Partially implemented | Three playable campaign levels and textual tips; Tide tips mention a mechanic absent from tutorial puzzles. |
| Settings | Partially implemented | Sound and haptics values persist, but no sound or haptic effect is integrated anywhere. Reset progress exists. |
| Accessibility | Untested / incomplete | No screen reader, contrast, text scaling, keyboard, or reduced-motion review. |
| Responsive/orientation | Partially constrained | Android manifest locks portrait. No screen-size/emulator test; game grid uses a square/board aspect ratio inside a column. |
| Feedback/animation | Incomplete | No integrated audio/haptic assets and no verified transitions/gameplay feedback beyond dialogs and visual state. |

## Technical health and architecture

- **Stack:** Flutter 3.50.2 stable, Dart 3.14.2; Android/Kotlin; package `com.rai515515.pzzle`; minSdk 23. `pubspec.yaml` has Flutter SDK and `flutter_test` only. No `.dart_tool/package_config.json` was available.
- **Structure:** pure Dart engines and CLI tools are separated from mode boards/adapters and shared shell. This is a sound baseline for eight small modes.
- **State:** immutable per-engine states and a shared undo stack; `PuzzleMode` uses `dynamic`, and `GameScreen` has mode-ID conditional controls, which increase coupling.
- **Errors/data:** `LevelLoader` decodes and casts bundled JSON without whole-file schema, dimension, ID, or mode validation. A malformed asset can surface as an uncaught cast/index exception during navigation. All current assets instantiated successfully; malformed data behavior remains unverified.
- **Persistence:** native key/value bridge stores JSON and settings. No device process-restart test.
- **Offline behavior:** source declares bundled assets; native app has no network permission. Actual package/build offline behavior cannot be verified because Flutter artifacts are missing.
- **Performance:** current 30-level sets and per-level solver runs are small. Solver searches can grow combinatorially, especially Reverse Domino placement enumeration, but generation is a development CLI action, not runtime. No profiling was possible.
- **Dependencies:** offline resolution is blocked by missing SDK package cache entries. No package was downloaded or installed.

## Testing/build pipeline and actual commands

| Exact command | Result | What it proves |
|---|---|---|
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/<mode>_gen.dart --verify` for each of the eight modes | PASS, each says `Verified 30 ... levels.` | Solver solvability and exact par within each bundled solver. Does not prove game UI/playability or independent rule agreement. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart /tmp/pzzle_m35_determinism.dart` | PASS for all eight modes; every in-memory generated collection exactly matched its stored 30 records | Confirms reproducible generator outputs under the current Dart SDK and bundled word list. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart analyze tool` | PASS: `No issues found!` | Generator/solver Dart analysis only, not Flutter app. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart format --output=none --set-exit-if-changed lib test tool` | PASS: 74 files, 0 changed | Formatting/parser check, not type analysis. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart /tmp/pzzle_m35_loadcheck.dart` | PASS: `Loaded 240 level configurations through their pure Dart engines.` | All records parse and engine constructors/initial states accept them; not `rootBundle` or UI asset loading. |
| `git diff --check` | PASS, no output | No whitespace errors in working diff. |
| `/home/rahul/dev/flutter/bin/flutter pub get --offline` | BLOCKED, exit 69: missing cached `leak_tracker_flutter_testing` required by SDK `flutter_test` | Dependency solver cannot create package configuration. Lock/config were not changed; no network package fetch attempted. |
| `/home/rahul/dev/flutter/bin/flutter test --no-pub` | FAIL before test discovery: requires `package:flutter_test` or `package:test` | No unit, widget, integration, or gameplay test executed. There is no `integration_test/` suite. |
| `/home/rahul/dev/flutter/bin/flutter analyze --no-pub` | FAIL: 1,229 unresolved/cascading issues beginning with missing `package:flutter/...` URIs | Not a meaningful source verdict without package configuration; it did not pass. |
| `/home/rahul/dev/flutter/bin/flutter build apk --no-pub --debug` | BLOCKED: attempts missing `android-arm-profile/linux-x64.zip` at Flutter artifact hash `243fd893673d44defeb76ee3f6d310a5f386b419`; DNS lookup for `storage.googleapis.com` fails | No APK produced. |
| `/home/rahul/dev/flutter/bin/flutter build appbundle --no-pub --release` | Same missing artifact and DNS failure | No release bundle/check completed. |
| `/home/rahul/Android/Sdk/platform-tools/adb devices -l` | BLOCKED: ADB server cannot bind `tcp:5037`, `Operation not permitted`; no AVD files and no emulator binary | No install, launch, screen-size, audio, haptics, or persistence device test. |

Flutter doctor identifies Flutter 3.50.2/Dart 3.14.2 and Android SDK 36.1.0, but also reports the ADB bind failure and unavailable network DNS. Local dependency cache lacks `leak_tracker_flutter_testing`; the Flutter Android profile artifact is absent. No version was changed and no dependency/artifact was downloaded.

### Test inventory

There are 22 files under `test/`, covering mode engines, level data, shared progress/registry, screen flows, tutorial and a widget test. They are **authored but unexecuted**. There are no `integration_test/` files. Generator `--verify` was run, but it is not gameplay integration testing.

## Assets, audio, and release configuration

- All level JSON and `assets/words.txt` are bundled through `pubspec.yaml`; all 240 JSON records instantiate in pure Dart.
- Word list has 30 entries and no license/source header. It is not the ENABLE list stated in the PLAN. Attribution/provenance is unresolved.
- Android launcher mipmap images exist at five densities; source/rights and visual appearance were not audited by rendering.
- No sound, music, audio player, haptics call, or media assets were found. Sound/haptics switches currently only persist preference values.
- Android app label `Pzzle`, package ID `com.rai515515.pzzle`, minSdk 23, portrait lock and version `1.0.0+1` are present.
- `android/app/build.gradle.kts` signs release with debug signing config. Release signing is not ready. No APK/AAB was produced.

## Bugs, risks, and prioritized backlog

| Priority | Task | Why | Affected files | Dependencies | Complexity | Acceptance criteria |
|---|---|---|---|---|---|---|
| P0 | Restore compatible Flutter package and engine artifacts, then establish green build/test gates | Current app cannot be built/tested in this environment; release acceptance is impossible without these checks | `pubspec.yaml`, `pubspec.lock`, Flutter local cache, Android build | Network/cache access or another provisioned Flutter runner; preserve pinned versions | Medium | Offline/reproducible dependency resolution, `flutter analyze`, `flutter test`, debug APK and release checks all pass without unreviewed version changes. |
| P1 | Resolve and implement Tide crate/standing-height rules; add crate-bearing curated levels | Advertised core mechanic has no campaign coverage and has a semantic conflict in PLAN | `PLAN.md`, `lib/modes/tide/`, `tool/tide_gen.dart`, `assets/levels/tide.json`, tests/tutorial | Design decision consistent with original spec | High | Rules unambiguous; engine/solver agree; multiple levels require crates; exact par and edge-case tests pass; tutorial demonstrates them. |
| P1 | Rework repetitive corridor/template campaigns | Many levels add length/arm counts instead of strategic variation | Echo/Lag/Reverse Domino generators/assets; Inkblot generator/assets | Existing engines/solvers | High | Each campaign has distinct mechanic-bearing layouts and meaningful route/placement alternatives; all levels solver-verified and human-playtested. |
| P1 | Complete word corpus with documented permitted source | 30 words cap content and do not match PLAN’s ENABLE description | `assets/words.txt`, Weight generator/tests, attribution docs | License/source approval; offline asset acquisition | Medium | Broad lexicon has provenance/license, stable bundled format, deterministic level set, solver and gameplay word checks pass. |
| P1 | End-to-end test every mode and tutorial on Android | No runtime, native persistence, navigation, touch or full-cycle evidence exists | `integration_test/`, all modes, shell, Android host | APK and device/emulator | High | Install/launch; complete representative level each mode, tutorial all modes, restart/undo/unlock/persistence/settings verified on device; captured test output. |
| P2 | Improve level authoring/quality gates | Par alone does not detect repetitive or trivial content | `tool/*_gen.dart`, level tests/assets | Revised level design | High | Add structural motif/solution-count/difficulty checks; every weak ID revised; progression reviewed by human playtests. |
| P2 | Implement sound/haptics or remove nonfunctional settings controls | Current controls promise behavior that does not occur | `lib/shell/settings_screen.dart`, `lib/shell/game_screen.dart`, mode actions, assets | Approved sound/haptic UX; no external service | Medium | Toggle changes corresponding feedback, persists, and has device tests; otherwise clearly remove unavailable option. |
| P2 | Add centralized asset schema validation and user-visible load errors | Malformed records currently fail via casts/indexes during navigation | `lib/core/level_loader.dart`, `lib/main.dart`, tests | Flutter test environment | Medium | Invalid mode/count/dimensions/fields fail with descriptive handled UI state; all current assets still load. |
| P2 | Finish Android release preparation | Current release build uses debug signing; icon/metadata visually unaudited | `android/app/build.gradle.kts`, manifest, launcher assets | Release owner signing material; never commit keystore | Medium | Release variant signs with external secure config; APK/AAB builds; package/version/icon/metadata checked. |
| P3 | Accessibility and responsive QA | Touch-only grid UI and fixed layouts have no accessibility evidence | shell and board widgets | Built app and device matrix | Medium | Screen reader labels, scalable text, contrast, hit targets and supported screen sizes validated. |

## Release readiness and next milestone

**Decision: not release-ready.** The eight documented modes and 240 source records exist, but game launch and runtime behavior are unverified. At minimum, the environment must resolve packages and engine artifacts; automated tests/builds must pass; a device/emulator run must cover real gameplay; and level quality/Tide rules/word source/signing must be addressed.

**Recommended next milestone:** provision a reproducible Flutter/Android runner with the project’s pinned SDK package graph and matching engine artifacts, then run tests/analyze/build before beginning content redesign. As soon as that gate is green, make the Tide crate rule and crate-level collection the first gameplay/content milestone because the current campaign and tutorial omit a headline mechanic. Follow with curated variety in Echo Steps, Lag, Reverse Domino and Inkblot, then device-playtest every mode.

## Git and change state

M2 implementation files/assets were already uncommitted when this audit started; they were preserved and recorded with the M3.5 deliverables in a feature-branch milestone commit. The M3.5 source change is limited to swipe direction handling in `lib/shell/game_screen.dart`. No dependencies were installed, no network fetch occurred, and no APK/AAB or release artifact was created.
