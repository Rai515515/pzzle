"""River Crossing: breadth-first over who is across and where the boat is (docs/specs/river.md)."""
from itertools import combinations

from common import main, shortest


def solve(data):
    rule, kinds, boat = data['rule'], data['kinds'], data['boat']
    n = len(kinds)
    assert len(data['names']) == n
    weights, limit = data.get('weights'), data.get('limit', 0)

    def safe(group):
        g = [kinds[i] for i in group]
        if rule == 'guard':
            if any(k in data['rowers'] for k in g):
                return True
            return not any(a in g and b in g for a, b in data['apart'])
        if rule == 'outnumber':
            monks = g.count('M')
            return monks == 0 or monks >= len(g) - monks
        if rule == 'couples':
            men = {k for k in g if k.isupper()}
            return not men or all(k.upper() in men for k in g if k.islower())
        return True

    def neighbours(state):
        across, far = state
        side = [i for i in range(n) if (i in across) == far]
        for size in range(1, boat + 1):
            for group in combinations(side, size):
                if not any(kinds[i] in data['rowers'] for i in group):
                    continue
                if limit and sum(weights[i] for i in group) > limit:
                    continue
                if rule != 'guard' and not safe(group):
                    continue
                after = across ^ frozenset(group)
                if safe(after) and safe(set(range(n)) - after):
                    yield sum(1 << i for i in group), (after, not far)

    moves = shortest((frozenset(), False), neighbours, lambda s: len(s[0]) == n)
    assert moves, 'nobody can get across'
    return moves, 'optimal', len(moves)


if __name__ == '__main__':
    main('river', solve)
