# PZZLE M3.6 Regression Test Report

## Executed checks

| Exact command | Result | What it establishes |
|---|---|---|
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/tide_gen.dart --verify` | PASS — `Verified 30 Tide levels.` | Each bundled Tide asset has a solver solution and stored par matches bundled solver. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/lag_gen.dart --verify` | PASS — 30 verified | Same for Lag. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/reverse_domino_gen.dart --verify` | PASS — 30 verified | Same for Reverse Domino. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/crease_gen.dart --verify` | PASS — 30 verified | Same for Crease after regenerated fold caps. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/echo_steps_gen.dart --verify` | PASS — 30 verified | Same for Echo Steps; level 30’s separate solution-count enumeration remains inconclusive. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/inkblot_gen.dart --verify` | PASS — 30 verified | Same for Inkblot. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/weight_of_words_gen.dart --verify` | PASS — 30 verified | Same for Weight of Words using bundled word data. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/migration_gen.dart --verify` | PASS — 30 verified | Same for Migration. |
| `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart analyze lib/modes/{tide,lag,reverse_domino,crease,echo_steps,inkblot,weight_of_words,migration}/*_engine.dart tool/*_solver.dart tool/*_gen.dart` | PASS — `No issues found!` | Pure Dart engines, solver, generator source is statically clean. Does not analyze Flutter UI. |
| `git diff --check` | PASS | No whitespace errors in current diff. |

## Flutter and Android checks

| Exact command | Result | Failure details |
|---|---|---|
| `/home/rahul/dev/flutter/bin/flutter analyze --no-pub` | BLOCKED/FAIL | No `.dart_tool/package_config.json` framework mapping; unresolved `package:flutter/services.dart`, `material.dart`, and cascade errors (1291 issues). These are not reliable source diagnostics until dependency config exists. |
| `/home/rahul/dev/flutter/bin/flutter test --no-pub` | BLOCKED | Exits before test discovery: no resolved dependency on `package:flutter_test` or `package:test`. No tests executed. |
| `/home/rahul/dev/flutter/bin/flutter build apk --debug --no-pub` | BLOCKED | Tries to fetch `android-arm-profile/linux-x64.zip` for engine hash `243fd893673d44defeb76ee3f6d310a5f386b419`; DNS lookup of `storage.googleapis.com` fails. No APK produced. |
| `/home/rahul/dev/flutter/bin/flutter build appbundle --release --no-pub` | BLOCKED | Same missing engine artifact/network DNS failure. No AAB produced. |
| `dart run tool/<mode>_gen.dart --verify` (initial attempt) | ENVIRONMENT FAILURE | Flutter cache initialization raced across parallel invocations (`engine.stamp.tmp.20`) and pub attempted `leak_tracker_flutter_testing` lookup. Re-run serially using direct cached Dart SDK succeeded for every generator. |

No Android device/emulator run, navigation test, persistence test, audio/haptics test, or real gameplay UI test is claimed. The earlier environment audit found no usable ADB/emulator setup; no APK was available for installation.

## Added regression coverage (authored, not executed)

- `test/modes/tide_engine_test.dart`: same-turn exit/water-rise win precedence; initial crate-set immutability.
- `test/modes/crease_engine_test.dart`: fold cap loss boundary.
- `test/levels/crease_levels_test.dart`: all data caps track `par + 2`.
- `test/modes/inkblot_board_test.dart`: selected inventory index remains valid after an inventory element is consumed.
- `test/modes/migration_engine_test.dart`: initial path immutability.
- `test/modes/echo_steps_engine_test.dart`: a blocked move advances timing and solver result matches a small independent exhaustive full-action BFS.

Because the Flutter test suite could not start, these test source files are evidence of regression cases being added, not evidence that they pass. There are no claimed executed widget, integration, or property-based tests.

## Level audit and counts

`PZZLE_240_LEVEL_AUDIT.json` contains exactly 240 records and the independent optimal action-sequence enumeration result/status for each. Every level is accepted by the relevant mode engine and passes its mode generator verifier. Exact optimal-sequence enumeration is complete for 239 levels; Echo Steps level 30 hit its explicit 5,000,000-state cap. The mode-by-mode totals and search qualifications are in `PZZLE_SOLUTION_ANALYSIS.md`.
