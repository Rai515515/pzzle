# Changelog

## Reconstruction checkpoint — 2026-12-10

- Preserved the starting `main` commit as `archive/pre-reconstruction-main-a5cbefb` and created `rebuild/20-distinct-games`.
- Added technical inventory, 20-system design reference, product design document, campaign catalogue, and formal Switchyard level specifications.
- Added versioned campaign parsing/progress, immutable session/undo/reset model, independent-verifier contracts, campaign audit hook, interactive tutorial interface, and a separate campaign shell.
- Added five handcrafted Switchyard levels, engine, independent witness verifier, custom miniature rail artwork, signal/junction/dispatch input, and regression tests.
- Made the new one-game collection the active app entry. Legacy campaign remains preserved but is not loaded by the new menu.
- Web release build passes. Flutter tests, Android APK build, and device runtime checks remain environment-blocked.
