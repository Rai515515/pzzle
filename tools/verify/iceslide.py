"""Ice Slide: breadth-first over puck positions and stars left (docs/specs/iceslide.md)."""
from common import main, shortest

STEPS = [(0, -1), (1, 0), (0, 1), (-1, 0)]


def solve(data):
    rows = data['rows']
    w, h = len(rows[0]), len(rows)
    assert all(len(r) == w for r in rows)
    text = ''.join(rows)
    where = lambda c: frozenset(i for i, k in enumerate(text) if k == c)
    rocks, sand = where('#'), where('s')
    two = 'Q' in text
    exits = [text.index('X')] + ([text.index('Y')] if two else [])
    pucks = tuple([text.index('P')] + ([text.index('Q')] if two else []))

    def neighbours(state):
        at, gems = state
        for k in range(len(at)):
            for d, (dx, dy) in enumerate(STEPS):
                cur, left = at[k], set(gems)
                while True:
                    x, y = cur % w + dx, cur // w + dy
                    if not (0 <= x < w and 0 <= y < h):
                        break
                    nxt = y * w + x
                    if nxt in rocks or nxt in at:
                        break
                    cur = nxt
                    left.discard(cur)
                    if cur in sand:
                        break
                if cur != at[k]:
                    yield k * 4 + d, (at[:k] + (cur,) + at[k + 1:], frozenset(left))

    moves = shortest((pucks, where('*')), neighbours,
                     lambda s: not s[1] and list(s[0]) == exits)
    assert moves, 'unsolvable or already solved'
    return moves, 'optimal', len(moves)


if __name__ == '__main__':
    main('iceslide', solve)
