"""Arrow Escape: breadth-first search over (arrows left, plates) (docs/specs/arrows.md).

Only taps that let an arrow escape are searched: a blocked tap just costs a heart.
"""
from collections import deque
from common import main

STEP = [(0, -1), (1, 0), (0, 1), (-1, 0)]
TURN = {'/': [1, 0, 3, 2], '\\': [3, 2, 1, 0]}


def fly(data, left, plates, k):
    """Flight of arrow k: the set of plates it crosses, or None when blocked."""
    w, h, pieces = data['w'], data['h'], data['pieces']
    stones = set(data.get('stones', []))
    busy = set(stones)
    for j in left:
        if j != k:
            busy.update(pieces[j]['cells'])
    head, d = pieces[k]['cells'][-1], pieces[k]['dir']
    x, y = head % w, head // w
    crossed, seen = [], set()
    while True:
        x, y = x + STEP[d][0], y + STEP[d][1]
        if not (0 <= x < w and 0 <= y < h):
            return crossed
        i = y * w + x
        if i in busy or (i, d) in seen:
            return None
        seen.add((i, d))
        if str(i) in plates:
            d = TURN[plates[str(i)]][d]
            crossed.append(str(i))


def solve(data):
    cells = [c for p in data['pieces'] for c in p['cells']]
    other = set(data.get('stones', [])) | {int(k) for k in data.get('plates', {})}
    assert len(cells) == len(set(cells)) and not set(cells) & other, 'overlap'
    start = (frozenset(range(len(data['pieces']))), tuple(sorted(data.get('plates', {}).items())))
    queue, seen = deque([(start, [])]), {start}
    while queue:
        (left, plates), moves = queue.popleft()
        if not left:
            return moves, 'solvable', len(moves)
        table = dict(plates)
        for k in left:
            crossed = fly(data, left, table, k)
            if crossed is None:
                continue
            after = dict(table)
            if data.get('flip'):
                for p in crossed:
                    after[p] = '/' if after[p] == '\\' else '\\'
            state = (left - {k}, tuple(sorted(after.items())))
            if state not in seen:
                seen.add(state)
                queue.append((state, moves + [k]))
        assert len(seen) < 1000000, 'search too large'
    raise AssertionError('unsolvable')


if __name__ == '__main__':
    main('arrows', solve)
