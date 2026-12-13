"""Pipe Connect: backtracking over every tile rotation counts solutions (docs/specs/pipes.md).

Tile bits: 1 north, 2 east, 4 south, 8 west. A rotation turns clockwise.
"""
from common import main


def turn(m):
    return ((m << 1) | (m >> 3)) & 15


def solve(data):
    w, h, tiles = data['w'], data['h'], data['tiles']
    wrap = data.get('wrap', False)
    assert len(tiles) == w * h
    steps = {1: (0, -1, 4), 2: (1, 0, 8), 4: (0, 1, 1), 8: (-1, 0, 2)}

    def next_(i, bit):
        dx, dy, back = steps[bit]
        x, y = i % w + dx, i // w + dy
        if wrap:
            x, y = x % w, y % h
        if not (0 <= x < w and 0 <= y < h):
            return None, back
        return y * w + x, back

    options = []
    for m in tiles:
        seen = {}
        cur = m
        for k in range(4):
            seen.setdefault(cur, k)
            cur = turn(cur)
        options.append(seen)
    domain = [set(o) for o in options]

    def prune(domain, queue):
        while queue:
            i = queue.pop()
            for bit in (1, 2, 4, 8):
                j, back = next_(i, bit)
                if j is None:
                    keep = {m for m in domain[i] if not m & bit}
                    if keep != domain[i]:
                        if not keep:
                            return False
                        domain[i] = keep
                        queue.append(i)
                    continue
                have = {bool(m & bit) for m in domain[i]}
                keep = {m for m in domain[j] if bool(m & back) in have}
                if keep != domain[j]:
                    if not keep:
                        return False
                    domain[j] = keep
                    queue.append(j)
        return True

    def connected(masks):
        seen, stack = {data['source']}, [data['source']]
        while stack:
            i = stack.pop()
            for bit in (1, 2, 4, 8):
                if masks[i] & bit:
                    j, _ = next_(i, bit)
                    if j not in seen:
                        seen.add(j)
                        stack.append(j)
        return len(seen) == w * h

    found = []

    def search(domain):
        if len(found) > 1:
            return
        pick = min((i for i in range(w * h) if len(domain[i]) > 1), key=lambda i: len(domain[i]), default=None)
        if pick is None:
            masks = [next(iter(d)) for d in domain]
            if connected(masks):
                found.append(masks)
            return
        for m in sorted(domain[pick]):
            trial = [set(d) for d in domain]
            trial[pick] = {m}
            if prune(trial, [pick]):
                search(trial)

    if prune(domain, list(range(w * h))):
        search(domain)
    assert len(found) == 1, '%d solutions' % len(found)
    moves = [i for i in range(w * h) for _ in range(options[i][found[0][i]])]
    assert moves, 'already solved'
    return moves, 'unique', len(moves)


if __name__ == '__main__':
    main('pipes', solve)
