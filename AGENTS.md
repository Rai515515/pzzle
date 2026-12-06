# AGENTS.md — rules for Codex (and any coding agent)

The owner does not code. You do all the coding. Work carefully, in small verified steps.

## Every task, in this order

1. **Understand** — Read `PLAN.md`, this file, `PROGRESS.md`, and the existing code you will touch. Do not assume; open the files.
2. **Plan** — Before writing code, add a checklist for this task to `PROGRESS.md` (what you will build, which files, which tests).
3. **Organise** — Follow the folder structure in `PLAN.md`. Small files (aim < 300 lines). One mode = one folder. No logic in widgets that belongs in the engine.
4. **Execute** — Minimal diffs. Do not rewrite working code. Do not touch other modes' folders unless the task requires it.
5. **Check** — All must pass before you call anything done:
   - `flutter analyze` (zero errors, zero warnings)
   - `flutter test`
   - `flutter build apk --debug`
   - `dart run tool/<mode>_gen.dart --verify` for every mode you touched (every level solvable).
   If something fails, find the root cause and fix it. Never skip, delete, or weaken a test to get green.
6. **Report** — Update `PROGRESS.md`: Done / Left / Issues / Decisions (any rule you had to guess). Commit.

## Hard rules

- Stack: Flutter (stable), Android only, minSdk 23, fully offline. Only allowed package: `shared_preferences` (+ `flutter_test`, `flutter_lints` for dev). Any other package needs a written reason in `PROGRESS.md` first.
- Game logic is pure Dart (no Flutter imports) so it is unit-testable.
- Every mode is deterministic: same level + same inputs = same result. No randomness at runtime.
- Never break another mode. Run the full test suite, not just yours.
- One mode = one branch (`mode/<name>`) or one clear commit series. Do not start the next mode until the current one passes all checks. Merge to `main` only when green.
- Commit messages: `<mode>: <what>` (e.g. `tide: add rising water rule`).
- If a rule in `PLAN.md` is ambiguous or makes levels impossible, pick the simplest fix, write it under "Decisions" in `PROGRESS.md`, and continue. Do not stop to ask.
- No backend, analytics, ads, network calls, or accounts.
