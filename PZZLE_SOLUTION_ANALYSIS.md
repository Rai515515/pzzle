# PZZLE M3.6 — Solution and Solver Analysis

## Scope and interpretation

This report distinguishes the number of **optimal action sequences** from the total number of valid plays. An optimal path count does not establish uniqueness of every possible valid path. No mode has a documented unique-solution requirement; multiple valid/optimal solutions are not inherently defects. The independently created enumerator used actual engine transitions and counted distinct action sequences (with up/down no-op equivalence in Echo Steps, reported as equivalence-normalized). Full per-level data is in `PZZLE_240_LEVEL_AUDIT.json`.

## Solver guarantees

| Mode | Bundled search | Guarantee / limitation |
|---|---|---|
| Tide | BFS over engine moves | Complete and minimum-move for the finite canonical state key. Water, position, sorted crates, and move phase are included. States after win/loss are terminal. |
| Lag | BFS over 5 input commands | Complete/minimum for the finite command-delay/guard-cycle state, with player, pending inputs, turn parity, and guard phases. |
| Reverse Domino | Enumerates pattern source, source type, inventory assignment, and push direction; simulates placements/push in engine | Finds minimum under the target-pattern model; not a generic state-space BFS. The pattern-cell cardinality and inventory constraints are checked. Multiple placement orderings are equivalent in result but distinct action sequences. |
| Crease | BFS over fold axis/side/line | Complete/minimum over reachable sheet states. State key includes dimensions and all cell stacks. Par is shortest fold count. |
| Echo Steps | A* with Manhattan lower bound | Complete/minimum for finite states if search terminates; heuristic is admissible (minimum remaining direct distance from current position or start for a later run). Full state includes run/tick/current and ghost paths. One representative globally blocked command preserves timing/no-op possibilities while avoiding equivalent commands. Level 30’s bundled verifier passed; independent enumeration hit a 5,000,000-state cap, so its count is unknown. |
| Inkblot | BFS over every legal cell/drop-index action | Complete/minimum for finite ink-set/inventory state. Every successful action consumes a drop; goal requires exact silhouette coverage. |
| Weight of Words | Enumerates dictionary word candidates per scale and disjoint tray assignments | Computes minimum submission action cost under the bundled dictionary and the solver’s action model. This is a combinatorial solver, not a generic engine-state BFS. Engine replay of every combinatorial witness was not independently demonstrated in this audit. Selecting the active scale repeatedly is accepted and can create arbitrarily longer redundant pre-submit action sequences. |
| Migration | BFS over four moves plus Land | Complete/minimum for the bounded delayed trail abstraction. State key stores leader, capped phase, relevant path tail, landed/win/loss. |

The eight generator `--verify` commands independently re-solved each asset’s par. This establishes a solution at the claimed minimum according to each bundled solver, not human uniqueness or puzzle quality.

## Optimal sequence enumeration results

All figures below count optimal action sequences, not final-state classes. Search was exhaustive for the mode’s bounded state/action model except Echo Steps level 30.

| Mode | Levels with exact optimal count | One optimal sequence | Multiple optimal sequences | Inconclusive |
|---|---:|---:|---:|---:|
| Tide | 30/30 | 30 | 0 | 0 |
| Lag | 30/30 | 0 | 30 | 0 |
| Reverse Domino | 30/30 | 0 | 30 | 0 |
| Crease | 30/30 | 3 | 27 | 0 |
| Echo Steps | 29/30 | 29 | 0 | 1 (level 30, 5,000,000-state cap) |
| Inkblot | 30/30 | 2 | 28 | 0 |
| Weight of Words | 30/30 | 13 | 17 | 0 |
| Migration | 30/30 | 11 | 19 | 0 |

Tide and Echo having a single optimal path does not imply a single longer valid path. Conversely, the many optimal counts in other modes are confirmed alternatives, not automatically defects. `PZZLE_240_LEVEL_AUDIT.json` records each count as a decimal string so large values are retained exactly.

## Engine/solver agreement and limits

Bundled verifiers call their mode solvers; most solvers call the gameplay engine transition directly. Reverse Domino’s solver likewise replays placements and the push through its engine. This tightens rule agreement but is not an independent implementation cross-check. An independent exhaustive small-board BFS comparison was added for Echo Steps and its blocked-action timing case; it is authored as a Flutter test but could not run because `package:flutter_test` has no resolved package configuration. The separate solution enumerator exercised engine actions, but it is not a substitute for executed differential tests across all possible states.

No global claim is made that every malformed JSON shape is safely rejected. Constructors generally cast fields directly and can throw; robust schema validation is a remaining task. All 240 stored records passed level asset shape checks and mode engine initialization in the independent audit. All generator verifiers passed directly with the cached Dart SDK.

## Important rule/content findings

- Tide contains zero crate levels. In the documented ordinary Sokoban rule, the player pushes a crate out of the destination cell and therefore cannot stand on the crate. Thus the specified `+1` standing-height bonus for being on a crate is unreachable under the current rule wording. This is a design contradiction, not a solver defect; no speculative mechanic was substituted.
- Exact full configurations (excluding level ID and par) have no duplicates within a mode. This does not establish absence of near-duplicates or all geometric/symmetry duplicates. Grid-only symmetry is insufficient for Reverse Domino because the shown pattern/directions carry most puzzle information; the 240-record report marks comprehensive symmetry/near-duplicate review as unproven.
- Reverse Domino’s 30 levels retain the documented familiar three-arm topology with varying arm lengths, a limited variety risk already noted in the M3.5 quality report.

## Evidence

- Commands: `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart tool/<mode>_gen.dart --verify` for all eight mode generators; every one printed `Verified 30 <Mode> levels.` and exited 0.
- Pure Dart analyzer command and result: `/home/rahul/dev/flutter/bin/cache/dart-sdk/bin/dart analyze lib/modes/{tide,lag,reverse_domino,crease,echo_steps,inkblot,weight_of_words,migration}/*_engine.dart tool/*_solver.dart tool/*_gen.dart` → `No issues found!`.
- Solution count cap: 5,000,000 explored states for Echo Steps level 30; status is inconclusive, not zero solutions. Bundled solver/generator verification found an optimal solution at par 12.
