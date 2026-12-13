"""Parking Jam (Rush Hour): breadth-first search for the fewest slides (docs/specs/parking.md)."""
from collections import deque
from common import main


def setup(data):
    w, h = data['w'], data['h']
    cars = data['cars']
    walls = {y * w + x for x, y in data.get('walls', [])}

    def cells(k, pos):
        x, y, length, way = cars[k]
        if way == 'h':
            return [y * w + pos + i for i in range(length)]
        return [(pos + i) * w + x for i in range(length)]

    start = tuple(c[0] if c[3] == 'h' else c[1] for c in cars)
    return w, h, cars, walls, cells, start


def bfs(data, cap=2000000):
    w, h, cars, walls, cells, start = setup(data)
    used = list(walls)
    for k, p in enumerate(start):
        used += cells(k, p)
    assert len(used) == len(set(used)), 'overlapping pieces'
    assert cars[0][3] == 'h' and cars[0][1] == data['exit'], 'target car must face the exit'
    goal = w - cars[0][2]
    assert start[0] != goal, 'already out'
    seen, queue = {start: None}, deque([start])
    while queue:
        state = queue.popleft()
        if state[0] == goal:
            moves = []
            while seen[state]:
                state, m = seen[state]
                moves.append(m)
            return moves[::-1]
        busy = set(walls)
        for k, p in enumerate(state):
            busy.update(cells(k, p))
        for k, p in enumerate(state):
            own = set(cells(k, p))
            limit = w if cars[k][3] == 'h' else h
            for step in (-1, 1):
                q = p + step
                while 0 <= q and q + cars[k][2] <= limit and not (set(cells(k, q)) - own) & busy:
                    nxt = state[:k] + (q,) + state[k + 1:]
                    if nxt not in seen:
                        seen[nxt] = (state, [k, q - p])
                        queue.append(nxt)
                    q += step
        assert len(seen) < cap, 'search too large'
    raise AssertionError('unsolvable')


def solve(data):
    moves = bfs(data)
    return moves, 'solvable', len(moves)


if __name__ == '__main__':
    main('parking', solve)
