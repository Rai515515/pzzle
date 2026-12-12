# PZZLE Bug Registry — Reconstruction

| ID | Severity | Status | Finding / evidence | Next action |
|---|---|---|---|---|
| REBUILD-001 | P1 verification | Environment blocked | Flutter tests do not start because the sandbox denies loopback socket binding. All test source remains unexecuted. | Run on a runner that permits the Flutter test server; require the full suite to pass. |
| REBUILD-002 | P1 Android | Environment blocked | Debug APK build needs missing `android-arm-profile/linux-x64.zip`; storage.googleapis.com DNS is unavailable. | Provision the matching Flutter artifact cache, rebuild and device-test. |
| REBUILD-003 | P2 analyzer | Open | Flutter 3.50.2 reports informational deprecations for Material imports across existing and new widgets; analyzer exits 1 with infos, no errors/warnings. | Identify supported material_ui packaging/migration path; avoid adding an unresolvable dependency. |
| REBUILD-004 | P1 scope | Open | Only Switchyard is implemented in the new collection (5/100 levels); remaining 19 types are not playable yet. | Complete game types by the declared M2–M5 groups. |
| REBUILD-005 | P2 runtime | Untested | Web release bundle compiles, but no browser/device is available to verify interactions, layout, tutorial persistence, or save/restart behavior. | Browser/device QA when runtime is available. |

No confirmed Switchyard rule defect was found in direct primary/alternate witness replay. Flutter/widget tests could not run, so this does not establish UI correctness. Historical M3.6 findings remain in `PZZLE_BUG_REGISTRY.md` on the archive branch/history and legacy code; they are not the new campaign’s bug registry.
