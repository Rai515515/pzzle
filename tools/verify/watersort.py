"""Water Sort: breadth-first search gives the optimal pour count (docs/specs/watersort.md)."""
from collections import deque
from common import main


def pour(tubes, caps, a, b):
    src, dst = tubes[a], tubes[b]
    if a == b or not src or len(dst) >= caps[b] or (dst and dst[-1] != src[-1]):
        return None
    run = len(src) - len(src.rstrip(src[-1]))
    n = min(run, caps[b] - len(dst))
    out = list(tubes)
    out[a], out[b] = src[:-n], dst + src[-n:]
    return tuple(out)


def solve(data):
    start, caps = tuple(data['tubes']), data['caps']
    assert len(start) == len(caps)
    for c in set(''.join(start)):
        assert ''.join(start).count(c) == data['size'], 'colour %s count' % c

    def done(t):
        return all(not x or (len(set(x)) == 1 and len(x) == data['size']) for x in t)

    seen, queue = {start: None}, deque([start])
    while queue:
        s = queue.popleft()
        if done(s):
            moves = []
            while seen[s]:
                s, m = seen[s]
                moves.append(m)
            return moves[::-1], 'solvable', len(moves)
        for a in range(len(s)):
            for b in range(len(s)):
                t = pour(s, caps, a, b)
                if t and t not in seen:
                    seen[t] = (s, [a, b])
                    queue.append(t)
        assert len(seen) < 2000000, 'search too large'
    raise AssertionError('unsolvable')


if __name__ == '__main__':
    main('watersort', solve)
