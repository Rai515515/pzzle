"""Sokoban: breadth-first search over (player, boxes) for the optimal walk (docs/specs/sokoban.md)."""
from collections import deque
from common import main

DIRS = [(0, -1), (1, 0), (0, 1), (-1, 0)]  # up right down left


def solve(data):
    rows = data['map']
    wall, goal, boxes, player = set(), set(), set(), None
    for y, row in enumerate(rows):
        assert len(row) == len(rows[0]), 'ragged map'
        for x, c in enumerate(row):
            if c == '#':
                wall.add((x, y))
            if c in '.*+':
                goal.add((x, y))
            if c in '$*':
                boxes.add((x, y))
            if c in '@+':
                assert player is None, 'two players'
                player = (x, y)
    assert player and len(boxes) == len(goal) and boxes != goal

    def inside(p):
        return 0 <= p[0] < len(rows[0]) and 0 <= p[1] < len(rows) and p not in wall

    start = (player, frozenset(boxes))
    seen, queue = {start: None}, deque([start])
    while queue:
        state = queue.popleft()
        p, b = state
        if b == goal:
            moves = []
            while seen[state]:
                state, d = seen[state]
                moves.append(d)
            return moves[::-1], 'solvable', len(moves)
        for d, (dx, dy) in enumerate(DIRS):
            q = (p[0] + dx, p[1] + dy)
            if not inside(q):
                continue
            nb = b
            if q in b:
                r = (q[0] + dx, q[1] + dy)
                if not inside(r) or r in b:
                    continue
                nb = b - {q} | {r}
            nxt = (q, nb)
            if nxt not in seen:
                seen[nxt] = (state, d)
                queue.append(nxt)
        assert len(seen) < 3000000, 'search too large'
    raise AssertionError('unsolvable')


if __name__ == '__main__':
    main('sokoban', solve)
