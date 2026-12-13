"""Laser Mirrors: follow the beam and try every choice it meets (docs/specs/laser.md).

Kinds: 1 '/', 2 '\\', 3 half-silvered '/', 4 half-silvered '\\'. Directions 0 N 1 E 2 S 3 W.
"""
from common import main

STEP = [(0, -1), (1, 0), (0, 1), (-1, 0)]
SLASH, BACK = [1, 0, 3, 2], [3, 2, 1, 0]


def solve(data):
    w, h = data['w'], data['h']
    walls, targets = set(data.get('walls', [])), set(data['targets'])
    stock = [data.get('mirrors', 0), data.get('splitters', 0)]
    src, sdir = data['source']
    assert src in walls, 'the lamp stands on a wall cell'
    found = []

    def walk(beams, seen, placed, empty, hit, left):
        """beams: (cell, direction) pairs still to follow, cell = where the light comes from."""
        if len(found) > 1:
            return
        if not beams:
            if targets <= hit:
                assert left == [0, 0], 'a solution leaves pieces spare, so it is not unique'
                key = sorted(placed.items())
                if key not in found:
                    found.append(key)
            return
        (cell, d), rest = beams[0], beams[1:]
        x, y = cell % w + STEP[d][0], cell // w + STEP[d][1]
        i = y * w + x
        if not (0 <= x < w and 0 <= y < h) or i in walls or (i, d) in seen:
            return walk(rest, seen, placed, empty, hit, left)
        seen = seen | {(i, d)}
        hit = hit | ({i} & targets)

        def go(kind):
            if kind is None:
                return [(i, d)]
            turned = (i, SLASH[d] if kind in (1, 3) else BACK[d])
            return [turned] if kind < 3 else [(i, d), turned]

        if i in placed:
            return walk(go(placed[i]) + rest, seen, placed, empty, hit, left)
        walk(go(None) + rest, seen, placed, empty | {i}, hit, left)
        if i in empty or i in targets:
            return
        for kind in (1, 2, 3, 4):
            slot = 0 if kind < 3 else 1
            if left[slot]:
                use = list(left)
                use[slot] -= 1
                walk(go(kind) + rest, seen, {**placed, i: kind}, empty, hit, use)

    walk([(src, sdir)], frozenset(), {}, frozenset(), frozenset(), stock)
    assert len(found) == 1, '%d solutions' % len(found)
    return [[c, k] for c, k in found[0]], 'unique', 0


if __name__ == '__main__':
    main('laser', solve)
