"""Peg Solitaire: depth-first search for a line down to one peg (docs/specs/pegs.md)."""
from common import main


def solve(data):
    rows = data['board']
    w = max(map(len, rows))
    cells = {(x, y) for y, r in enumerate(rows) for x, c in enumerate(r) if c in 'o.'}
    pegs = frozenset((x, y) for y, r in enumerate(rows) for x, c in enumerate(r) if c == 'o')
    dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)]
    if data.get('diagonal'):
        dirs += [(1, 1), (-1, -1)]
    goal = data.get('goal')
    goal = goal and (goal % w, goal // w)
    assert len(pegs) >= 3
    jumps = [((x, y), (x + dx, y + dy), (x + 2 * dx, y + 2 * dy))
             for x, y in sorted(cells) for dx, dy in dirs
             if (x + dx, y + dy) in cells and (x + 2 * dx, y + 2 * dy) in cells]
    dead = set()

    def search(state):
        if len(state) == 1:
            return [] if goal is None or goal in state else None
        if state in dead:
            return None
        for a, b, c in jumps:
            if a in state and b in state and c not in state:
                rest = search(state - {a, b} | {c})
                if rest is not None:
                    return [[a[1] * w + a[0], c[1] * w + c[0]]] + rest
        dead.add(state)
        assert len(dead) < 3000000, 'search too large'
        return None

    moves = search(pegs)
    assert moves is not None, 'unsolvable'
    return moves, 'solvable', len(moves)


if __name__ == '__main__':
    main('pegs', solve)
