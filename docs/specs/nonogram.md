# Nonogram
Pitch: use the number clues to ink a hidden picture.

## Rules
- Each row and column lists the lengths of its inked blocks in order, separated by 1+ blanks.
- A smudged clue (-1, shown ?) is one block of any length of at least 1.
- Cells are blank, inked or crossed; crosses are notes and count as blank.
- Win: inked cells satisfy every row and column clue. No fail state. Inking a wrong cell costs stars.

Move = [cell, value] (0 blank, 1 ink, 2 cross). Skill: deduction. Each picture is proven unique.

## Levels
1. Discovery: 5x5 heart, big clues.
2. Application: 8x8 boat, start from long blocks.
3. Combination: smudged numbers.
4. Strategy: owl, many short blocks; crossing out matters.
5. Mastery: rain and umbrella, few lines resolve on their own.

Tutorial: 4x4; hand inks three cells, player finishes.
