# Minesweeper (no guess)
Pitch: open every safe square using only the numbers.

## Rules
- A number counts mines in the up-to-8 surrounding squares. Ponds are not squares.
- Opening a 0 opens its neighbours. Opening a mine ends the attempt (undo or reset).
- Flags are notes. Win: every square without a mine is open.

Move = [cell, action] (0 open, 1 flag). Skill: deduction. Every board is proven clearable with no guess.

## Levels
1. Discovery: 5x5. 2. Application: comparing neighbouring numbers. 3. Combination: ponds (holes).
4. Strategy: dense 8x8. 5. Mastery: 9x9 whose end needs the total mine count.

Frustrations: mis-taps (undo, costs a star). Tutorial: 4x4.
