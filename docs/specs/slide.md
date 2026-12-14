# Sliding Tiles

A w by h tray holds tiles 1..w*h-1 and one gap (0). A move pushes a tile that touches the gap side-on into it. Win: tiles read 1,2,3.. row by row with the gap last. Move = cell of the pushed tile.

par is the fewest moves, proved by breadth-first search.
