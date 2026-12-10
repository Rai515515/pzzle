# PZZLE Release Readiness

**Assessment date:** 2026-12-10
**Decision:** **Not ready for release**
**Repository:** `/home/rahul/pzzle`, branch `mode/reverse_domino`, HEAD `e3b2eaf55fc49f7b11967401c7c30449d9c1f743`

## Readiness by platform

| Platform / target | Declared support | Build status | Runtime status | Readiness |
|---|---|---|---|---|
| Android | Yes; minSdk 23, portrait-only, application ID `com.rai515515.pzzle` | **Blocked.** `flutter build apk --no-pub --debug` and `flutter build appbundle --no-pub --release` stop trying to fetch missing Flutter artifact `android-arm-profile/linux-x64.zip`; DNS to `storage.googleapis.com` fails. | **Not tested.** No emulator/AVD or emulator binary is installed. ADB server startup fails to bind port 5037 (`Operation not permitted`). | **Not ready.** No APK/AAB, installation, launch, gameplay or process-restart evidence. |
| iOS | No | Not configured/tested; no iOS platform folder or Apple toolchain available | Not tested | Unsupported / out of scope |
| Web | No | Not configured; Flutter doctor reports Chrome unavailable | Not tested | Unsupported / out of scope |
| Linux desktop | No | Flutter doctor reports Linux toolchain present but `eglinfo` absent; no Linux build attempted | Not tested | Unsupported / out of scope |

## Verified configuration

- Flutter 3.50.2 stable and Dart 3.14.2 are installed at `/home/rahul/dev/flutter`.
- Android SDK 36.1.0 is present; Java 17 is available.
- `android/app/src/main/AndroidManifest.xml` sets application label `Pzzle`, launcher activity, and portrait orientation.
- `android/app/build.gradle.kts` sets application ID `com.rai515515.pzzle`, minSdk 23, SDK-managed target/compile SDK, and version from `pubspec.yaml` (`1.0.0+1`).
- No network permission appears in the app manifest; this matches the offline design.
- Density-specific launcher mipmap images exist under `android/app/src/main/res/mipmap-*`. Their rendered appearance, safe area, and source/license were not verified.
- Level and word data are declared as bundled Flutter assets. Pure Dart constructors accepted all 240 puzzle records, but APK asset packaging and `rootBundle` reads were not run.
- Progress and settings use a native Android `SharedPreferences` method channel implemented in `MainActivity.kt`; this source path is present but has not run on device.

## Build and dependency evidence

`/home/rahul/dev/flutter/bin/flutter pub get --offline` exits 69. SDK `flutter_test` requires `leak_tracker_flutter_testing`, which is missing from the local Pub cache. `.dart_tool/package_config.json` is absent. No package versions were changed, no packages were installed, and no network download was attempted.

Both build commands below fail before Gradle produces an artifact:

```text
/home/rahul/dev/flutter/bin/flutter build apk --no-pub --debug
```

```text
/home/rahul/dev/flutter/bin/flutter build appbundle --no-pub --release
```

The Flutter tool needs `android-arm-profile/linux-x64.zip` for engine revision `243fd893673d44defeb76ee3f6d310a5f386b419`; it is missing locally. DNS lookup of `storage.googleapis.com` fails. **No successful build is claimed.**

## Runtime and QA status

The correct SDK ADB command was attempted:

```text
/home/rahul/Android/Sdk/platform-tools/adb devices -l
```

ADB cannot start its daemon because it cannot bind `tcp:5037` under the current environment (`Operation not permitted`). No AVD files or emulator executable were found. The app has therefore not been installed or launched. No touch, tutorial, progression, undo/reset, persistence, settings, screen-size, sound, haptics, performance, or crash test is claimed.

The repository has 22 authored files in `test/`, but `flutter test --no-pub` exits before running tests due to missing package configuration. No `integration_test/` suite exists. Pure Dart generator verification passed for all 240 levels; this does not test Android app integration.

## Release blockers

1. Restore reproducible Flutter package resolution and the matching Android engine artifacts without changing pinned dependencies blindly.
2. Pass Flutter analysis and all unit/widget tests; add integration coverage for navigation and progression.
3. Produce a debug APK and release-check build successfully.
4. Configure external release signing. `android/app/build.gradle.kts` currently signs the release build with the debug signing config; it is not a store release configuration.
5. Install and test on Android. At least one physical device or functioning emulator is required; test all eight modes, tutorials, level unlocking, undo/reset, completion/loss, preferences, process-restart persistence, portrait layout and touch behavior.
6. Resolve the Tide crate rule/content gap and improve weak repetitive level families documented in `PZZLE_LEVEL_QUALITY_REPORT.md`.
7. Expand and document the 30-word dictionary source; the planned ENABLE lexicon is not present and current `assets/words.txt` has no provenance/license notice.
8. Implement sound/haptics or remove the misleading settings controls. Current switches only persist boolean values; no audio or haptic integration/assets were found.
9. Visually inspect launcher icons, layouts, accessibility, contrast and text scaling on actual devices.

## Release decision

PZZLE is **implemented in source but remains pre-alpha/unverified as an application**. The game might be playable once built, but current evidence cannot establish that it launches or completes a play loop. It must not be described as release-ready or device-tested. The shortest path to a valid release assessment is to restore the offline Flutter/Android artifact cache, run the full automated suite and builds, then perform the device matrix above before signing a release artifact.
