"""Water Jugs: breadth-first over fill levels; -1 is the tap or sink (docs/specs/jugs.md)."""
from common import main, shortest


def solve(data):
    caps, start, goal = data['caps'], tuple(data['fill']), data['goal']
    assert all(0 <= f <= c for f, c in zip(start, caps))
    assert goal not in start, 'already measured'
    ends = list(range(len(caps)))
    if data.get('tap'):
        ends = [-1] + ends

    def neighbours(s):
        for a in ends:
            for b in ends:
                if a == b:
                    continue
                t = list(s)
                if a < 0:
                    t[b] = caps[b]
                elif b < 0:
                    t[a] = 0
                else:
                    n = min(t[a], caps[b] - t[b])
                    t[a] -= n
                    t[b] += n
                if tuple(t) != s:
                    yield [a, b], tuple(t)

    moves = shortest(start, neighbours, lambda s: goal in s)
    assert moves, 'cannot be measured'
    return moves, 'optimal', len(moves)


if __name__ == '__main__':
    main('jugs', solve)
