"""Tango: backtracking over every cell counts all fillings (docs/specs/tango.md)."""
from common import main


def solve(data):
    rows = data['givens']
    n = len(rows)
    grid = [{'S': 1, 'M': 2, '.': 0}[c] for r in rows for c in r]
    signs = data.get('signs', [])
    for a, b, k in signs:
        assert abs(a - b) in (1, n) and k in ('=', 'x')
    found = []

    def fine(i):
        x, y = i % n, i // n
        for line in ([grid[y * n + j] for j in range(n)], [grid[j * n + x] for j in range(n)]):
            if line.count(1) > n // 2 or line.count(2) > n // 2:
                return False
            if any(line[j] and line[j] == line[j + 1] == line[j + 2] for j in range(n - 2)):
                return False
        for a, b, k in signs:
            if i in (a, b) and grid[a] and grid[b] and (grid[a] == grid[b]) != (k == '='):
                return False
        return True

    assert all(fine(i) for i in range(n * n) if grid[i]), 'givens break a rule'

    def search(i):
        if len(found) > 1:
            return
        if i == n * n:
            found.append(list(grid))
            return
        if grid[i]:
            search(i + 1)
            return
        for v in (1, 2):
            grid[i] = v
            if fine(i):
                search(i + 1)
            grid[i] = 0

    search(0)
    assert len(found) == 1, '%d solutions' % len(found)
    return [[i, found[0][i]] for i in range(n * n) if not grid[i]], 'unique', 0


if __name__ == '__main__':
    main('tango', solve)
