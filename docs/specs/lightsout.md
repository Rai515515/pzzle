# Lights Out
Pitch: every press flips a patch of lamps; get them all dark.

## Rules
- Pressing a lamp flips it and its orthogonal neighbours (diagonal neighbours on "x" boards).
- Stones (a dark, b lit) flip like lamps but cannot be pressed. Wrap boards join opposite edges.
- Win: no lamp lit. No fail state.

Move = pressed cell. Skill: parity reasoning. Every board has exactly one press set (proven by
Gaussian elimination over GF(2)); order is free; par = size of that set.

## Levels
1. Discovery: 3x3. 2. Application: 6x3 hall. 3. Combination: stones. 4. Strategy: diagonal wiring.
5. Mastery: wrapping floor with stones.

Frustrations: losing track (undo; hint accounts for every press made). Tutorial: one press, then finish.
