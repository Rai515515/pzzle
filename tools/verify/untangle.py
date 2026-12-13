"""Untangle: breadth-first search for the fewest dot moves (docs/specs/untangle.md)."""
from collections import deque
from common import main


def cross(o, a, b):
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])


def on(p, a, b):
    return (cross(a, b, p) == 0 and min(a[0], b[0]) <= p[0] <= max(a[0], b[0])
            and min(a[1], b[1]) <= p[1] <= max(a[1], b[1]))


def tangled(data, at):
    holes, edges = data['holes'], data['edges']
    pos = [holes[i] for i in at]
    for n, p in enumerate(pos):
        if any(n not in e and on(p, pos[e[0]], pos[e[1]]) for e in edges):
            return True
    for i, (a, b) in enumerate(edges):
        for c, d in edges[i + 1:]:
            if len({a, b, c, d}) < 4:
                continue
            p, q, r, s = pos[a], pos[b], pos[c], pos[d]
            if (cross(p, q, r) * cross(p, q, s) < 0) and (cross(r, s, p) * cross(r, s, q) < 0):
                return True
    return False


def solve(data):
    start = tuple(data['at'])
    pinned = set(data.get('pinned', []))
    assert len(set(start)) == len(start), 'two dots in one hole'
    assert tangled(data, start), 'already untangled'
    seen, queue = {start: None}, deque([start])
    while queue:
        state = queue.popleft()
        used = set(state)
        for n in range(len(state)):
            if n in pinned:
                continue
            for h in range(len(data['holes'])):
                if h in used:
                    continue
                nxt = state[:n] + (h,) + state[n + 1:]
                if nxt in seen:
                    continue
                seen[nxt] = (state, [n, h])
                if not tangled(data, nxt):
                    moves = []
                    while seen[nxt]:
                        nxt, m = seen[nxt]
                        moves.append(m)
                    return moves[::-1], 'solvable', len(moves)
                queue.append(nxt)
        assert len(seen) < 1500000, 'search too large'
    raise AssertionError('unsolvable')


if __name__ == '__main__':
    main('untangle', solve)
