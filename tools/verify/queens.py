"""Queens: backtracking over rows counts every placement (docs/specs/queens.md)."""
from itertools import combinations
from common import main


def solve(data):
    regions = data['regions']
    n, k = len(regions), data['stars']
    blots = set(data.get('blots', []))
    region = ''.join(regions)
    assert len(region) == n * n and len(set(region)) == n
    found = []
    rows = []
    for y in range(n):
        cells = [y * n + x for x in range(n) if y * n + x not in blots]
        rows.append([c for c in combinations(cells, k)
                     if all(b - a > 1 for a, b in zip(c, c[1:]))])
    col = [0] * n
    reg = dict.fromkeys(region, 0)

    def search(y, above, chosen):
        if len(found) > 1:
            return
        if y == n:
            found.append(list(chosen))
            return
        for row in rows[y]:
            if any(abs(c % n - a % n) <= 1 for c in row for a in above):
                continue
            for c in row:
                col[c % n] += 1
                reg[region[c]] += 1
            # a column or region that can no longer be filled ends the branch
            left = n - y - 1
            if (all(col[x] <= k and k - col[x] <= (left + 1) // 2 for x in range(n))
                    and all(v <= k for v in reg.values())
                    and all(v == k or any(region[i] == r for i in range((y + 1) * n, n * n))
                            for r, v in reg.items())):
                search(y + 1, row, chosen + list(row))
            for c in row:
                col[c % n] -= 1
                reg[region[c]] -= 1

    search(0, (), [])
    assert len(found) == 1, '%d solutions' % len(found)
    return [[c, 1] for c in found[0]], 'unique', 0


if __name__ == '__main__':
    main('queens', solve)
