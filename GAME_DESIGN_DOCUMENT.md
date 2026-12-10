# PZZLE Game Design Document — Reconstruction

## Product intent

PZZLE is an offline-first collection of twenty compact puzzle games with five individually authored levels each. The player learns a self-contained mechanic, applies it in a short campaign, and can inspect explicit goals, undo, reset, request a hint, and resume saved progress. The campaign contains exactly 100 active levels; the prior 240-level campaign is historical and does not contribute to count or progression.

## Audience and experience

- Short sessions, touch-first, playable with mouse/keyboard for development and accessibility.
- Each type teaches one clear mental model, adds a constraint in levels 2–4, and combines the full model in level 5.
- Fair failure: explain the rule that caused it, preserve undo, and avoid hidden randomness.
- Visuals communicate rules: color is paired with labels/shapes/patterns; state changes animate from real engine transitions.

## Collection

| # | Game | Core reasoning | Visual language |
|---:|---|---|---|
| 1 | Switchyard | Route scheduling and collision avoidance | miniature railway diorama |
| 2 | Circuit Weaver | Port matching, polarity, resource-limited connectivity | electrical workbench |
| 3 | Shadow Lab | Discrete ray geometry and occlusion | optical laboratory |
| 4 | Gravity Zero | Stable-state planning under cardinal gravity | physics chamber |
| 5 | Magnet Works | Signed forces and interference | magnetic lab |
| 6 | Waterworks | Directed flow and exact volume allocation | water-control miniature |
| 7 | Crate Logic | Push planning, conveyors and deadlocks | warehouse |
| 8 | Mirror Maze | Ray tracing and reflector routing | neon optics chamber |
| 9 | Time Loop | Synchronized recorded action histories | temporal laboratory |
| 10 | Perfect Fit | Exact cover with geometric pieces | design studio |
| 11 | Number Loom | Intersecting integer constraints | mathematical instrument |
| 12 | Word Forge | Explicit-lexicon word transformations | typographic workshop |
| 13 | Signal Relay | Delayed packet scheduling and capacity | communication network |
| 14 | Color Alchemy | Ordered operations over discrete color vectors | illustrated alchemy lab |
| 15 | Ecosystem | Planning a deterministic population simulation | miniature ecology |
| 16 | Bridge Builder | Load routing through a bounded support graph | construction table |
| 17 | Pressure Point | Integer pressure propagation and capacity control | hydraulic room |
| 18 | Pattern Machine | Finite cellular automaton inverse design | digital lab |
| 19 | Tactical Grid | Unit roles, deterministic enemy response, turn budget | readable tabletop battlefield |
| 20 | Portal Cartographer | Orientation-aware graph traversal through portals | dimensional architecture |

## Campaign structure

1. Five levels per game, with fixed authored IDs `01`–`05`.
2. Level 1 introduces the main verb; the tutorial is interactive and uses the same active board and engine.
3. Level 2 introduces one new constraint; level 3 combines constraints; level 4 tests sequencing; level 5 is the capstone.
4. Each level has short player-facing objective text, an optional ordered hint, a solution witness, a declared par metric, mechanic tags, and an expected failure explanation.
5. Unlocking is sequential within a type. All twenty types are available from the collection menu. Best score and completion persist offline.

## Shared product features

- Game collection with 20 named cards, mechanic description, unique palette/shape motif, completion state.
- Five-level map per game with difficulty markers and solved/best-score state.
- Game session with objective always visible, contextual actions, undo, reset, hint, pause/exit, completion and retry.
- Progress storage versioned by game and campaign schema; migration must not map legacy level IDs into new level IDs.
- Settings for text motion/animation, SFX, haptics, and tutorial replay/skip/disable. A control is exposed only when it has a real behavior.
- Keyboard controls for desktop/browser development and screen-reader semantics for touch controls.

## Tutorial design

Each game’s first level has tutorial steps represented as game-state predicates, not timer-only text. The tutorial highlights a real board object, demonstrates at most one action, then waits for player input and confirms the expected reducer transition. Invalid input leaves the step active and gives a concise explanation; hints demonstrate only the next action. Skip exits the overlay without bypassing level rules. Completion is stored per game; replay is available from its game card.

## Art direction and production

The shared shell uses restrained typography, spacing, motion, and navigation. Each game has its own original custom-drawn board language and interaction feedback. Initial campaign art uses Flutter Canvas/vector painting, so it is local, scalable, and has no external license dependency. If generated or external artwork/audio is added later, the asset registry records author/source/license/attribution/file/use. Animations interpolate between immutable engine states and can be interrupted; they never make rule decisions.

## Completion definition

A game is complete only after its five specifications, engine, board, independent verifier, interactive tutorial, help/hints, undo/reset, persistence, accessibility labels, tests, and five level replay checks pass. The whole product requires exactly 20 complete games and 100 active levels, full test/analyze/build gates, and a documented device/browser visual review. See `GAME_MECHANICS_REFERENCE.md` for exact rule equations and `LEVEL_SPECIFICATIONS.md` for authored level records as they are produced.
