# PZZLE Build and Release Report — Reconstruction Checkpoint

**Decision:** Not release-ready.  
**Current active entry:** `lib/main.dart` launches `ReconstructionApp` with the one completed module, Switchyard.  
**Active content:** 1 game / 5 levels. Target remains 20 games / 100 levels.

## Build/tool status

- Flutter 3.50.2 stable, Dart 3.14.2, Android SDK 36.1.0, Java 17.
- `/home/rahul/dev/flutter/bin/flutter build web --release --no-pub` — successful Web release compilation. No browser is installed; no runtime test.
- `/home/rahul/dev/flutter/bin/flutter build apk --debug --no-pub` — blocked before Gradle by missing Android profile engine artifact and offline DNS. No APK.
- `flutter test --no-pub` — blocked before test discovery by sandbox loopback socket restriction.
- ADB device discovery cannot start the daemon because the environment denies binding port 5037. No emulator/device runtime test.
- Web assets include the new `assets/campaigns/` data. Legacy JSON remains in the source repository and asset declaration during staged migration, but is not referenced by the new launched app or its campaign catalog. It must be removed from active packaging once compatibility/regression review is complete; the archive branch preserves the original state.

## Release gaps

Only one of twenty games is implemented. Full automated tests and analysis are not green/executable. The game has not been played in an actual browser or device; accessibility, tutorial interactions, progress persistence, audio/haptics, small-screen rendering, and performance remain unverified. Android debug/release packaging and signing have not been demonstrated. Do not publish or describe this checkpoint as a finished product.
