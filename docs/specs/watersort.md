# Water Sort
Pitch: pour coloured liquids until every tube holds one colour.

## Rules
- Tubes hold up to their capacity (normally `size` = 4 units). Each colour has exactly `size` units.
- A pour moves the top run of one colour from a tube into another that is empty or has the same
  colour on top, as much of the run as fits. Full targets and self-pours are illegal.
- Win: every tube is empty or holds all `size` units of one colour. Stuck with no legal pour: undo or reset.

Move = [from, to]. Skill: planning ahead. Any winning sequence counts; par is the shortest (BFS).

## Levels
1. Discovery: two colours, two spares.
2. Application: three colours buried three deep.
3. Combination: a tube that holds only two.
4. Strategy: four colours and a single spare.
5. Mastery: six colours, one full spare and one half spare.

Frustrations: dead ends (unlimited undo, reset). Tutorial: hand pours once, player finishes.
