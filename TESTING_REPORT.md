# PZZLE Testing Report — Reconstruction Checkpoint

**Date:** 2026-12-10  
**Branch:** `rebuild/20-distinct-games`  
**Scope:** Campaign foundation and Switchyard 5-level campaign.

## Executed

| Command/check | Result | Scope |
|---|---|---|
| Direct Dart script `/tmp/pzzle_switchyard_verify.dart` | PASS, five levels | Parses each authored record, calls the independent verifier, verifies every listed alternate witness, replays each primary action through `SwitchyardEngine`, and confirms win/par. This is an audit smoke script; it is outside the repository and is not a substitute for the permanent Flutter suite. |
| `/home/rahul/dev/flutter/bin/flutter analyze --no-pub` | 38 informational findings, no errors/warnings; exits 1 | Most infos are SDK deprecations for `package:flutter/material.dart` in Flutter 3.50.2; new code is type-checked. Four prior collection-inference warnings were corrected. |
| `/home/rahul/dev/flutter/bin/flutter build web --release --no-pub` | PASS | Compiles the new active `main.dart` and campaign assets. It does not prove browser interaction. |
| `/home/rahul/dev/flutter/bin/flutter test --no-pub` | BLOCKED before tests | Flutter test device cannot bind `127.0.0.1` test server socket (`Operation not permitted`). No individual test ran. |
| `/home/rahul/dev/flutter/bin/flutter build apk --debug --no-pub` | BLOCKED | Missing Android artifact `android-arm-profile/linux-x64.zip`, engine revision `243fd893673d44defeb76ee3f6d310a5f386b419`; DNS for `storage.googleapis.com` fails. |
| `git diff --check` | PASS | No whitespace errors at the checked point. |

## Permanent tests authored, not executed

- `test/games/core/campaign_level_test.dart`: required campaign metadata and malformed-field rejection.
- `test/games/core/game_session_test.dart`: invalid input, action history, undo, terminal lock, reset.
- `test/games/switchyard/switchyard_campaign_test.dart`: all five assets, independent witness replay, engine replay, par consistency, alternate witnesses, invalid actions, collision timing, immutable state.

No browser screenshot, accessibility tree, touch, app restart persistence, or device gameplay test is claimed. These are open verification tasks, not passing tests.
