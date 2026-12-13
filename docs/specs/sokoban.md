# Sokoban
Pitch: push every crate onto a mark.

## Rules
- The keeper walks up, down, left or right. Walls block.
- Walking into a crate pushes it one cell if the cell beyond is free floor. One crate at a time, no pulling.
- Win: every crate on a mark (crates = marks). No fail state; deadlocks are undone with undo/reset.

Move = direction 0 up, 1 right, 2 down, 3 left. Par = fewest steps (BFS). Any winning walk counts.

## Levels
1. Discovery: one crate, choose the pushing side.
2. Application: two crates behind a doorway; order matters.
3. Combination: posts and tight corners between two marks.
4. Strategy: a crate already on a mark has to move again.
5. Mastery: three crates and three marks in one stockroom.

Frustrations: deadlocks (free undo); fiddly swipes (also tap or keys). Tutorial: one push, then finish.
