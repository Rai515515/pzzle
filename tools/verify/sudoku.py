"""Sudoku: exhaustive search proves exactly one solution (docs/specs/sudoku.md)."""
from common import main


def units_of(data):
    n, bw, bh = data['size'], data['boxW'], data['boxH']
    units = [[r * n + c for c in range(n)] for r in range(n)]
    units += [[r * n + c for r in range(n)] for c in range(n)]
    for br in range(0, n, bh):
        for bc in range(0, n, bw):
            units.append([(br + r) * n + bc + c for r in range(bh) for c in range(bw)])
    if data.get('diagonals'):
        units.append([i * n + i for i in range(n)])
        units.append([i * n + n - 1 - i for i in range(n)])
    return units


def solve(data):
    n = data['size']
    start = [0 if ch == '.' else int(ch) for row in data['givens'] for ch in row]
    assert len(start) == n * n
    units = units_of(data)
    peers = [set() for _ in start]
    for u in units:
        for i in u:
            peers[i].update(j for j in u if j != i)
    for i, v in enumerate(start):
        assert not v or all(start[j] != v for j in peers[i]), 'givens clash'

    def options(g, i):
        used = {g[j] for j in peers[i]}
        return [d for d in range(1, n + 1) if d not in used]

    found = []

    def search(g):
        best = None
        for i, v in enumerate(g):
            if not v:
                o = options(g, i)
                if best is None or len(o) < len(best[1]):
                    best = (i, o)
        if best is None:
            found.append(list(g))
            return
        i, o = best
        for d in o:
            g[i] = d
            search(g)
            g[i] = 0
            if len(found) > 1:
                return

    search(list(start))
    assert len(found) == 1, '%d solutions' % len(found)
    answer = found[0]
    # Order the moves the way a person would find them: singles first.
    g, moves = list(start), []
    while 0 in g:
        pick = next((i for i, v in enumerate(g) if not v and len(options(g, i)) == 1), None)
        if pick is None:
            for u in units:
                for d in range(1, n + 1):
                    spots = [i for i in u if not g[i] and d in options(g, i)]
                    if len(spots) == 1:
                        pick = spots[0]
                        break
                if pick is not None:
                    break
        if pick is None:
            pick = min((i for i, v in enumerate(g) if not v), key=lambda i: len(options(g, i)))
        g[pick] = answer[pick]
        moves.append([pick, answer[pick]])
    return moves, 'unique', 0


if __name__ == '__main__':
    main('sudoku', solve)
