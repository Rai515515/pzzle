# PLAN.md — Pzzle spec

Items marked **[guess]** are design guesses: keep them unless they make the mode unplayable; log any change in `PROGRESS.md` → Decisions.

## 1. Product

- App name: **Pzzle**. Android package: `com.rai515515.pzzle`. Flutter project name: `pzzle`.
- Android, Flutter, minSdk 23, portrait, offline, no backend. Only package: `shared_preferences`.
- Style: dark minimal. Background `#0E0F12`, surface `#1A1C22`, text `#E8E8EA`, one accent per mode. Flat shapes, no images needed for M1–M3. Short tween animations (≤200 ms).
- 8 modes × 30 levels at launch (more later). Levels unlock in order within a mode; all modes unlocked from start.

## 2. Architecture

### Shared shell (built once, used by all modes)
Home → Mode select (8 tiles with progress x/30) → Level select (grid of 30, locked/unlocked/solved with stars) → Game screen → Win dialog (moves vs par, next level) and Settings (sound/haptics toggle, reset progress).
Game screen always has: title, move counter, par, **Undo**, **Reset**, **Help** (rules text from the mode).

### PuzzleMode interface (`lib/core/puzzle_mode.dart`)
```dart
abstract class PuzzleMode<S> {
  String get id;            // 'tide'
  String get title;         // 'Tide'
  String get rulesText;     // shown in Help
  Color get accent;
  S loadLevel(Map<String, dynamic> json); // parse level → initial state
  S? applyInput(S state, Object input);   // null = illegal input
  bool isWon(S state);
  bool isLost(S state);     // false for modes with no lose state
  Widget buildBoard(BuildContext c, S state, void Function(Object input) onInput);
}
```
- State `S` is immutable. Undo = stack of previous states (kept in shell). Reset = reload level.
- Rule logic lives in `lib/modes/<mode>/<mode>_engine.dart` (pure Dart). The `PuzzleMode` class is a thin adapter; the board widget only renders and sends inputs.
- Progress: `shared_preferences` key `progress_<mode>` → JSON `{ "solved": {"1": bestMoves, ...} }`. Stars: 3 = ≤ par, 2 = ≤ par×1.5, 1 = solved.

### Levels
- `assets/levels/<mode>.json` = `{ "mode": "tide", "levels": [ {level}, ... ] }`.
- Common level fields: `id` (1..30), `w`, `h`, `grid` (list of `h` strings, `w` chars each), `par` (optimal moves from solver), plus mode fields below.
- Levels are **generated** by `tool/<mode>_gen.dart` (seeded, reproducible). The generator uses the same engine + a solver (BFS/brute force) to keep only solvable levels, sorted by difficulty (solution length / branching). `--verify` re-solves every level in the asset and fails if any is unsolvable or `par` is wrong.

### Folder structure
```
lib/
  main.dart
  core/        puzzle_mode.dart, mode_registry.dart, level_loader.dart, progress_store.dart, grid.dart (shared Pos/Dir helpers)
  shell/       home_screen.dart, mode_select_screen.dart, level_select_screen.dart, game_screen.dart, win_dialog.dart, settings_screen.dart, theme.dart
  modes/<mode>/ <mode>_engine.dart, <mode>_mode.dart, <mode>_board.dart
assets/levels/<mode>.json
tool/<mode>_gen.dart, tool/<mode>_solver.dart
test/core/..., test/modes/<mode>_engine_test.dart, test/levels/<mode>_levels_test.dart
```

### Inputs
Grid modes: swipe = move in direction; tap cell = select/place. Each mode documents its own inputs in `rulesText`.

## 3. The 8 modes (precise rules)

Grid chars common to all: `#` wall, `.` floor, `P` player start, `E` exit.

### 3.1 Tide (M1)
- Top-down grid. Each floor cell has a height 0–5, given in `heights` (list of strings of digits, same size as grid).
- Water level `W` starts at 0. After every `riseEvery` player moves (level field, default 2) **[guess]**, `W += 1`.
- Crates `C`: pushed Sokoban-style (player walks into crate, crate moves one cell if target is floor without crate). A crate adds +1 to its cell's standing height.
- Player moves 4-dir. Can step up at most +1 height; can step down any amount. Can stand on a crate.
- **Lose**: after water rises, player's standing height < `W`. **Win**: player steps onto `E`.
- Input: swipe.

### 3.2 Echo Steps (M2)
- Level has `runs` (2–4). Each run starts from `P` with a step budget `T` (level field).
- Previous runs replay as ghosts, tick-synced with your current run (tick 1 = everyone's 1st move).
- Plates `a/b/c` open doors `A/B/C` of the same letter while **any** player or ghost stands on a plate of that letter. Closed door = wall.
- A ghost whose recorded move goes into a closed door or wall stays put that tick (it does not re-plan).
- Player and ghosts do not block each other. Ghost of run k ends at its last position after its moves run out.
- **Win**: in any run, player reaches `E`. Runs used beyond `runs` = fail (Reset). Input: swipe; button **End run** (or auto at `T`).

### 3.3 Crease (M2)
- A paper sheet `w×h`. Some cells have a coloured dot (`r/g/b/y`), some have a target ring (`R/G/B/Y`) — both are printed on the paper and move with it.
- Fold: choose an interior grid line and a side; that side flips over the line onto the other side. Allowed only if the flipping side is ≤ the other side (no overhang) **[guess]**. Mirrored cells stack as layers; the sheet shrinks.
- **Win**: every target ring shares a stack with a dot of the same colour, within `par + 2` folds max **[guess]**. Order matters because each fold mirrors everything already stacked.
- Input: swipe from an edge toward a line picks the side and the line nearest the finger release.

### 3.4 Inkblot (M2)
- Grid with walls; silhouette cells marked `s` (target), others `.`.
- Inventory `drops`: list of strengths (e.g. `[2,1,1]`). Tap a cell + chosen drop: ink fills all cells reachable by BFS within distance `n` (4-dir), not passing walls **or already-inked cells** **[guess, makes order matter]**. The dropped cell itself must be un-inked.
- **Win**: all drops used and inked set == silhouette set exactly. Ink outside the silhouette is allowed mid-way but means you cannot win (show red).

### 3.5 Weight of Words (M3)
- Letter masses (fixed table): vowels A E I O U = 1; L N R S T = 2; D G H M P = 3; B C F K W Y V = 4; J Q X Z = 5 **[guess]**.
- Level: tray of letters (with counts) and one or two scales, each with a target mass.
- Build a word on each scale's pan from tray letters (each tray letter used at most once overall). Word must be in the bundled dictionary (`assets/words.txt`, ENABLE public-domain list filtered to 3–7 letters).
- **Win**: every scale balances (word mass == target). Generator must verify ≥ 1 solution using the same dictionary.
- Input: tap tray letters to append, tap pan word to remove last letter, Submit.

### 3.6 Migration (M3)
- Grid with walls, nest `N` (start), target shape cells `t`. Flock = leader + `k` followers (level field).
- Each move, the leader steps 4-dir. Followers form a trail: follower i stands where the leader was `i×delay` moves ago (`delay` level field, default 1); before that they wait at `N`.
- Leader cannot enter walls; it may cross the trail.
- Button **Land** at any time. **Win**: set of bird cells (distinct) == target set exactly, and no two birds share a cell.

### 3.7 Lag (M1)
- Grid maze. Inputs go into a queue; the move executed on turn t is the input from turn t−2. Queue shown on screen (2 upcoming arrows). First two turns execute nothing. **Wait** button = no-op input.
- Moving into a wall = stay put.
- Hazards: spikes `^` are up on even turns, down on odd turns; guards `g` patrol back and forth along a fixed row/column path (`guards` field: path list), one step per turn.
- **Lose**: player on spike-up cell or same cell as a guard (or swapping cells with one). **Win**: player reaches `E`.
- Input: swipe / Wait.

### 3.8 Reverse Domino (M1)
- Shown: the final fallen pattern (cells with a fallen domino + its fall direction), plus fixed blocks `#`.
- Inventory: `plain` count and `split` count. Plain falls in its push direction and pushes the next cell in that direction. Split falls forward **and** pushes both perpendicular neighbours **[guess]**.
- Player places standing pieces on empty cells, then picks one piece and one direction to push (exactly one push).
- Simulation: falling chain, breadth-first by tick; a domino pushed from two sides at once falls in the direction of the first push in reading order **[guess]**. A push into a wall/empty cell stops.
- **Win**: resulting fallen set (cell + direction) == shown pattern exactly and all pieces used. Input: tap to place/cycle piece type, long-press piece + swipe to push.

## 4. Milestones

- **M1** — Shell + Tide + Lag + Reverse Domino, 30 levels each (generated + verified), debug APK builds.
- **M2** — Crease, Echo Steps, Inkblot (30 levels each).
- **M3** — Weight of Words, Migration (30 levels each).
- **M4** — Polish: per-mode 3-level tutorial, sound/haptics, app icon, release AAB signing (keystore NOT committed), Play Store listing text in `store/listing.md`.

Definition of done per mode: engine unit tests (rules + win/lose), generator `--verify` passes on 30 levels, playable on device via debug APK, `PROGRESS.md` updated.
