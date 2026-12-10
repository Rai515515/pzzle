# PZZLE Level Quality Report

**Date:** 2026-12-10
**Repository:** `/home/rahul/pzzle`
**Method:** Static inspection of all JSON records and generators, structural fingerprints excluding `id`/`par`, exact solver verification, and instantiation of every record through its pure Dart engine. No human playtest or running-game observation was possible.

## Summary

The collections contain **240 records and 240 distinct structural configurations**. All 240 have the par stored by their bundled solver. That demonstrates asset uniqueness and solvability under the solver’s own rules; it does **not** establish puzzle variety, independent solvability, human difficulty, or strategic quality. No collection has human playtest evidence. Quality is therefore **mixed and below release standard**, despite the successful verifier runs.

## Findings by mode

“Weak level IDs” below name every level flagged by this static audit. A shared range means the stated weakness applies to each listed ID; it does not mean the puzzle is unsolvable.

| Mode | Weak level IDs | Finding and evidence |
|---|---|---|
| Tide | 1–30 | Every `grid` has zero `C` cells. `tool/tide_gen.dart` builds a single self-avoiding route through walls and assigns a rising height profile. The level collection never exercises the documented crate/push mechanic. Most choices are route execution under a timer, with little branching. These levels do not teach the advertised full rules. The tutorial’s second Tide tip says to use crates, but the first three campaign levels contain none. |
| Lag | 1–30 | `tool/lag_gen.dart` places walls around one self-avoiding path and exactly one spike on that path. The resulting maze has no route choices; the main puzzle is queue timing. IDs 1–20 have no guards; IDs 21–30 add only a two-cell patrol (`path.length == 2`), so guard behavior barely varies. Solver par ranges 5–13 but mostly reflects path length/timing rather than richer strategy. |
| Reverse Domino | 1–30 | `tool/reverse_domino_gen.dart` produces the same centered three-arm split-piece template for every level: one split at the junction, a right arm, an up arm and a down arm. Only arm lengths change. The 30 JSONs are structurally distinct but not mechanically distinct; there are no spatially varied cascades, obstacles or alternative branch topologies. Par 5–9 mostly tracks piece count. |
| Echo Steps | 1–30 | All levels are 3-row maps with only the middle row traversable. IDs 1–15 scale a single door/plate corridor with two runs; IDs 16–30 add a second door/plate but remain straight corridors with three runs. This tests timing but provides no route planning, alternate paths, or varied ghost placement. Par rises from 3 to 12 mostly with corridor length. |
| Inkblot | 1–30 | All puzzles have 2 or 3 drops, and stored par is exactly the number of drops (2 or 3), so the par value does not express placement difficulty. The generator creates the silhouette from its own random drops, guaranteeing a construction witness but not curating ambiguity or teaching distinct placement strategies. Levels **1 and 27 contain no walls**, making the wall-blocking rule irrelevant in those puzzles. |
| Weight of Words | 1–30 | Every single-scale puzzle (IDs 1–20) is seeded from a known source word placed directly in the tray; the two-scale puzzles (21–30) combine two such words. The 30-entry list is the entire dictionary, with no source/provenance statement. This is a small word-recovery exercise, not a broad weighing/word strategy collection. Targets and tray often reveal the answer family. Par measures tile placements and does not quantify lexical ambiguity. |
| Crease | 1–10 | IDs 1–9 contain exactly one matching color pair and solve in one or two folds; ID 10 has two pairs and par 2. These are useful demonstrations but weak campaign puzzles if the sequence is intended to reach meaningful decisions by this point. Across all IDs, the sheet is a mostly blank rectangle with randomly placed markers and a fixed `maxFolds: 8`; the generator filters by par only and does not curate move ambiguity or near-duplicate visual motifs. |
| Migration | 1–30 | The generator first creates a random leader walk and derives target cells from that same walk, then adds incidental walls. This guarantees a witness but does not curate route choice or formation themes. Duplicate target formations occur at **IDs 1 and 2** (one follower, delay 1, targets `[[1,1],[1,2]]`) and **IDs 4 and 5** (two followers, delay 1, targets `[[1,1],[2,1],[1,2]]`); the grids differ, but the core objective repeats. All levels share the same random-walk construction and need human review; this is a quality-review flag, not a claim of unsolvability. |

Crease IDs 11–30 were not individually flagged as weak by these static checks. They remain **untested by humans** and are not thereby certified as good.

## Difficulty, diversity, and par

- Solver par distributions are present for all eight modes. Exact recorded ranges: Tide 3–10; Lag 5–13; Reverse Domino 5–9; Echo Steps 3–12; Crease 1–6; Inkblot 2–3; Weight of Words 4–12; Migration 2–10.
- Only the counts and solver distances are verified. No mode records branching factor, number of optimal solutions, number of plausible alternatives, or human solve-time. The systems generally treat par as a complexity proxy; that is insufficient to claim a balanced easy/medium/hard mix.
- A structural fingerprint that omitted ID and par confirmed 30 unique configurations in every mode. This does not prevent near-duplicates: Reverse Domino demonstrates how a family can be unique in data yet repeat one template.
- Generator/solver rules share engine transitions in most modes, so a shared semantic error can validate itself.

## Corrective work and remaining work

The audit fixed a gameplay input defect in `lib/shell/game_screen.dart`: swipe direction now comes from accumulated drag displacement instead of force-unwrapping `primaryVelocity`, which could fail for a drag with no reported fling velocity.

No levels were regenerated or edited in this audit. Changes to Tide crate behavior would require resolving the design text’s conflict between “push Sokoban-style” and “can stand on a crate”; silently choosing a new interaction would alter the rules. The content still needs curated, mechanic-bearing redesign, particularly all Tide, Echo Steps, Lag, Reverse Domino and Inkblot levels, and the flagged Crease/Migration records.

## Acceptance status

- **Stored levels:** 240/240 loaded and instantiated through their pure Dart engine constructors.
- **Solver verification:** 240/240 pass bundled exact-par verifiers.
- **Generator determinism:** verified for all eight modes; regenerated in-memory collections matched stored JSON records exactly.
- **Distinct configurations:** 240/240 by normalized structural fingerprint.
- **Independent rule verification:** not established for engines whose solver delegates to the same engine.
- **Human quality/playtesting:** 0/240; running application unavailable.
- **Release quality:** not accepted. Quality improvements and human playtesting remain required.
