"""Kakuro: exhaustive search over digit sets counts solutions (docs/specs/kakuro.md)."""
from common import main


def runs_of(data):
    rows = data['grid']
    w, h = len(rows[0]), len(rows)
    white = [c == '.' for r in rows for c in r]
    clues = {i: (d, a) for i, d, a in data['clues']}
    runs = []
    for i, (down, across) in clues.items():
        assert not white[i]
        for total, step, more in ((across, 1, lambda j, s=i: j // w == s // w), (down, w, lambda j: j < w * h)):
            if not total:
                continue
            cells, j = [], i + step
            while j < w * h and more(j) and white[j]:
                cells.append(j)
                j += step
            assert len(cells) >= 2, 'run of one cell'
            runs.append((total, cells))
    for i, is_white in enumerate(white):
        if is_white:
            assert sum(i in c for _, c in runs) == 2, 'cell %d needs two runs' % i
    return white, runs


def solve(data):
    white, runs = runs_of(data)
    mine = {i: [k for k, (_, c) in enumerate(runs) if i in c] for i, v in enumerate(white) if v}
    grid = dict.fromkeys(mine, 0)
    found = []

    def options(i):
        out = set(range(1, 10))
        for k in mine[i]:
            total, cells = runs[k]
            used = {grid[c] for c in cells if grid[c]}
            left = total - sum(used)
            free = sum(1 for c in cells if not grid[c])
            good = set()
            for d in range(1, 10):
                if d in used:
                    continue
                others = [x for x in range(1, 10) if x not in used and x != d]
                if sum(others[:free - 1]) <= left - d <= sum(others[len(others) - free + 1:] if free > 1 else []):
                    good.add(d)
            out &= good
        return out

    def search():
        if len(found) > 1:
            return
        best = None
        for i in grid:
            if not grid[i]:
                o = options(i)
                if best is None or len(o) < len(best[1]):
                    best = (i, o)
        if best is None:
            found.append(dict(grid))
            return
        i, o = best
        for d in sorted(o):
            grid[i] = d
            search()
            grid[i] = 0

    search()
    assert len(found) == 1, '%d solutions' % len(found)
    return [[i, found[0][i]] for i in sorted(found[0])], 'unique', 0


if __name__ == '__main__':
    main('kakuro', solve)
