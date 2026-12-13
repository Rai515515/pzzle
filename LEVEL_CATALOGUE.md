# Level catalogue

100 levels. Evidence: unique = one answer proven; optimal = fewest moves proven; no-guess / solvable as named.
Generated from assets/levels/*.json (each written by tools/verify/<id>.py).

## Sudoku
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Little boxes | Rows, columns and boxes: only one digit fits | unique | - |
| 2 | Only one home | Full 9 by 9: find the one place a digit can go | unique | - |
| 3 | Crossed paths | New rule: both diagonals also hold 1 to 9 | unique | - |
| 4 | Pointing fingers | A box can rule out a digit along a line | unique | - |
| 5 | Twins | Two cells sharing two digits lock them away | unique | - |

## Nonogram
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Little heart | Count the blocks in each line | unique | - |
| 2 | Sailing boat | Bigger sheet: start from the longest clues | unique | - |
| 3 | Teapot | New: some numbers are smudged out | unique | - |
| 4 | Night owl | Short broken clues: cross out to make progress | unique | - |
| 5 | Umbrella weather | Whole-board reasoning, few easy lines | unique | - |

## Minesweeper
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | First field | A number counts the mines touching it | unique | - |
| 2 | Pairs | Compare neighbouring numbers to split them apart | unique | - |
| 3 | Ponds | New: ponds are not squares and hold no mines | unique | - |
| 4 | Crowded meadow | Dense mines: threes and fours everywhere | unique | - |
| 5 | Count them all | The last squares need the total mine count | unique | - |

## Flow
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Join the dots | Draw each pair and leave no square empty | unique | 4 |
| 2 | Corners | Paths must bend around each other | unique | 5 |
| 3 | Pinned | New: ink blots that no path may cross | unique | 5 |
| 4 | The long way | Few colours, so some path snakes far | unique | 4 |
| 5 | Knot garden | Six colours around three blots | unique | 6 |

## Water Sort
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | First pour | Pour matching colours together | solvable | 7 |
| 2 | Buried | Dig a colour out from under two others | solvable | 10 |
| 3 | The short glass | New: one tube only holds two | solvable | 10 |
| 4 | One spare | Only one empty tube: order is everything | solvable | 14 |
| 5 | Six inks | Six colours with a spare and a half spare | solvable | 20 |

## Parking Jam
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Blocked in | Move what blocks the red car | solvable | 3 |
| 2 | Chain reaction | The blocker is blocked too | solvable | 11 |
| 3 | Traffic cones | New: cones that never move | solvable | 9 |
| 4 | Back up first | The red car must reverse before it can leave | solvable | 16 |
| 5 | Gridlock | A long untangling with little free tarmac | solvable | 27 |

## Sokoban
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Get behind it | Pushing only: walk round to choose the direction | solvable | 6 |
| 2 | Two crates | Two crates: which one goes first? | solvable | 37 |
| 3 | The doorway | A one-wide door: push through, never park in it | solvable | 38 |
| 4 | Step off the mark | A finished crate must move again to let you by | solvable | 58 |
| 5 | The stockroom | Three crates share one narrow lane | solvable | 44 |

## Arrows
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Way out | Only an arrow with a clear path can leave | solvable | 7 |
| 2 | Long tails | Long arrows block whole lines | solvable | 10 |
| 3 | Bent ones | New: arrows bend, and stones never move | solvable | 10 |
| 4 | Mirrors | Diagonal plates turn a flight a quarter | solvable | 12 |
| 5 | Swinging plates | Each plate swings after an arrow passes | solvable | 12 |

## Queens
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Five courts | One crown per row, column and colour | unique | - |
| 2 | No touching | Crowns block all eight neighbours | unique | - |
| 3 | Ink blots | New: blotted squares can never hold a crown | unique | - |
| 4 | Grand estate | Long thin regions: rule out whole lines | unique | - |
| 5 | Twin stars | Two crowns in every row, column and region | unique | - |

## Tango
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Sun and moon | Equal shares, never three alike in a row | unique | - |
| 2 | Twins | New: = means the two squares match | unique | - |
| 3 | Opposites | New: x means the two squares differ | unique | - |
| 4 | Wide sky | An 8 by 8 sky needs counting down whole lines | unique | - |
| 5 | Signs alone | A single square given: the signs do the rest | unique | - |

## Kakuro
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Small sums | Across and down sums share squares | unique | - |
| 2 | Threes | Longer runs with forced digit sets | unique | - |
| 3 | Two doors | New: a black wall splits the board into linked rooms | unique | - |
| 4 | Long runs | Four and five square runs | unique | - |
| 5 | Ledger | A full page of crossing sums | unique | - |

## Bridges
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Stepping stones | Each island needs exactly its number of bridges | unique | - |
| 2 | Double spans | Two bridges may run side by side | unique | - |
| 3 | One island group | No closed-off club: everything must connect | unique | - |
| 4 | Archipelago | Many possible spans that must not cross | unique | - |
| 5 | Grand crossing | The largest sea: deduce from corners inward | unique | - |

## Light Up
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | First light | Light every square; bulbs never see each other | unique | - |
| 2 | Numbered posts | A number counts the bulbs beside that post | unique | - |
| 3 | Blank walls | New: many posts carry no number | unique | - |
| 4 | Long corridors | Few walls: each bulb reaches far | unique | - |
| 5 | Night shift | Ten by ten with sparse numbers | unique | - |

## Lights Out
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | First switches | A press flips the lamp and its neighbours | unique | 3 |
| 2 | The long hall | Press order never matters: chase the light down | unique | 6 |
| 3 | Cold stones | New: stone lamps glow but cannot be pressed | unique | 7 |
| 4 | Slanted wires | New wiring: a press flips the diagonals | unique | 7 |
| 5 | No edges | The floor wraps: edges touch the far side | unique | 7 |

## Pipe Connect
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | First drips | Turn each piece until nothing leaks | unique | 28 |
| 2 | Dead ends | Lamps at the ends must all be fed | unique | 26 |
| 3 | Longer runs | Edges are walls: start there | unique | 52 |
| 4 | Round the back | New: pipes wrap from one side to the other | unique | 31 |
| 5 | Waterworks | A large network: one answer only | unique | 71 |

## Code Breaker
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Three seals | Read the dots: place and colour | solvable | 4 |
| 2 | Doubles | New: a colour may appear twice | solvable | 4 |
| 3 | Cold case | New: only old guesses; crack it from the clues | solvable | 1 |
| 4 | Six inks | Six colours and fewer rows | solvable | 5 |
| 5 | The vault | Five places, seven colours | solvable | 6 |

## Untangle
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Loose knot | Move dots until no two strings cross | solvable | 2 |
| 2 | Braces | Extra strings across the ring | solvable | 3 |
| 3 | Pinned down | New: pinned dots cannot move | solvable | 3 |
| 4 | Cat's cradle | Seven dots, every move must count | solvable | 4 |
| 5 | Fisherman | Eight dots in a thicket of string | solvable | 4 |

## Peg Solitaire
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Three jumps | Jump a peg over its neighbour to remove it | solvable | 3 |
| 2 | The cross | Plan the order so no peg is stranded | solvable | 5 |
| 3 | Home hole | New: the last peg must finish in the ringed hole | solvable | 7 |
| 4 | Triangle | New board: pegs also jump along the diagonal | solvable | 13 |
| 5 | Arrowhead | Many pegs, one survivor | solvable | 18 |

## Block Fit
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | Small tray | Place every piece to fill the tray | unique | - |
| 2 | Five shapes | Bigger pieces, five columns | unique | - |
| 3 | Odd tray | New: the tray has holes and notches | unique | - |
| 4 | Turn them | New: pieces can be rotated | unique | - |
| 5 | Cabinet | A large rotating puzzle | unique | - |

## Laser Mirrors
| L | Title | Purpose | Evidence | Par |
|---|---|---|---|---|
| 1 | First bounce | Bend the beam through every star | unique | - |
| 2 | Zigzag | Three mirrors in one unbroken path | unique | - |
| 3 | Half silver | New: a half mirror splits the beam in two | unique | - |
| 4 | Stonework | Blocks cut off the easy routes | unique | - |
| 5 | Prism hall | Splitters and mirrors together | unique | - |
