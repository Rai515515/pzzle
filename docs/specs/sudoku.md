# Sudoku
Pitch: fill the grid so every row, column and box holds each digit once.

## Rules
- N x N grid split into boxes (4x4: 2x2, 6x6: 3 wide x 2 high, 9x9: 3x3).
- Every row, column and box contains 1..N exactly once. With `diagonals`, both diagonals too.
- Given digits cannot be changed. Any other cell may be set, changed or erased; clashes are shown, not blocked.
- Win: grid full and no rule broken. No fail state.

Actions: tap a cell, tap a digit (or eraser). Move = [cell, digit], digit 0 erases.
Skill: deduction. Alternative solutions: none (every board is proven unique).

## Levels
1. Discovery: 6x6, naked singles only.
2. Application: 9x9, needs hidden singles.
3. Combination: diagonal rule added.
4. Strategy: cannot be finished without box-line (locked candidate) elimination.
5. Mastery: cannot be finished without naked pairs.

Frustrations: typos (undo, erase); losing track (clashing digits are hatched).
Tutorial (4x4): hand fills two cells, player fills the rest.
