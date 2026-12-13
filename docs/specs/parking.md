# Parking Jam (Rush Hour)
Pitch: shuffle the cars until the red one can drive out.

## Rules
- Cars occupy 2 or 3 squares and slide only along their length, through empty squares.
- Cones never move. The gate is on the right edge of the red car's row.
- Win: the red car's nose reaches the right edge. No fail state.

Move = [car, squares] (negative = left/up); any distance is one move. Par = fewest moves (BFS).
Skill: planning a chain of dependencies.

## Levels
1. Discovery: move the blockers. 2. Application: blocked blockers. 3. Combination: cones.
4. Strategy: the red car must reverse. 5. Mastery: 27-move gridlock.

Frustrations: shuffling aimlessly (undo, hint, par shown). Tutorial: 3 cars.
