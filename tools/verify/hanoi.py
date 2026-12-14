"""Tower of Hanoi: breadth-first over peg contents (docs/specs/hanoi.md)."""
from common import main, shortest


def solve(data):
    start = tuple(tuple(p) for p in data['pegs'])
    discs = sorted(d for p in start for d in p)
    assert discs == list(range(1, len(discs) + 1)), 'discs must be 1..n'
    assert all(list(p) == sorted(p, reverse=True) for p in start), 'big disc on small'
    goal = data['goal']

    def neighbours(s):
        for a in range(len(s)):
            for b in range(len(s)):
                if a != b and s[a] and (not s[b] or s[b][-1] > s[a][-1]):
                    t = list(s)
                    t[a], t[b] = s[a][:-1], s[b] + (s[a][-1],)
                    yield [a, b], tuple(t)

    moves = shortest(start, neighbours, lambda s: len(s[goal]) == len(discs))
    assert moves, 'unsolvable or already solved'
    return moves, 'optimal', len(moves)


if __name__ == '__main__':
    main('hanoi', solve)
