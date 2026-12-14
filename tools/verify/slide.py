"""Sliding Tiles: breadth-first over tile orders, so par is optimal (docs/specs/slide.md)."""
from common import main, shortest


def solve(data):
    w, h, start = data['w'], data['h'], tuple(data['tiles'])
    assert sorted(start) == list(range(w * h)), 'bad tiles'
    goal = tuple(list(range(1, w * h)) + [0])

    def neighbours(s):
        gap = s.index(0)
        for i in range(w * h):
            if abs(i % w - gap % w) + abs(i // w - gap // w) == 1:
                t = list(s)
                t[gap], t[i] = t[i], 0
                yield i, tuple(t)

    moves = shortest(start, neighbours, lambda s: s == goal)
    assert moves, 'unsolvable or already solved'
    return moves, 'optimal', len(moves)


if __name__ == '__main__':
    main('slide', solve)
