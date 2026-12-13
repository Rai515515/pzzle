"""Bridges (Hashi): backtracking over every span counts solutions (docs/specs/bridges.md)."""
from common import main


def spans(islands):
    out = []
    for a, (x, y, _) in enumerate(islands):
        for dx, dy in ((1, 0), (0, 1)):
            best = None
            for b, (u, v, _) in enumerate(islands):
                if (dy == 0 and v == y and u > x) or (dx == 0 and u == x and v > y):
                    dist = u - x + v - y
                    if best is None or dist < best[0]:
                        best = (dist, b)
            if best:
                out.append((a, best[1]))
    return out


def solve(data):
    islands = data['islands']
    edges = spans(islands)

    def crosses(e, f):
        (a, b), (c, d) = edges[e], edges[f]
        h, v = (e, f) if islands[a][1] == islands[b][1] else (f, e)
        (a, b), (c, d) = edges[h], edges[v]
        if islands[c][0] != islands[d][0] or islands[a][1] != islands[b][1]:
            return False
        return (islands[a][0] < islands[c][0] < islands[b][0]
                and islands[c][1] < islands[a][1] < islands[d][1])

    cross = [[f for f in range(len(edges)) if f != e and crosses(e, f)] for e in range(len(edges))]
    need = [n for _, _, n in islands]
    room = [sum(2 for e in edges if i in e) for i in range(len(islands))]
    value = [None] * len(edges)
    found = []

    def connected():
        seen, stack = {0}, [0]
        while stack:
            i = stack.pop()
            for k, (a, b) in enumerate(edges):
                if value[k] and i in (a, b):
                    j = a + b - i
                    if j not in seen:
                        seen.add(j)
                        stack.append(j)
        return len(seen) == len(islands)

    def search(k):
        if len(found) > 1:
            return
        if k == len(edges):
            if not any(need) and connected():
                found.append(list(value))
            return
        a, b = edges[k]
        room[a] -= 2
        room[b] -= 2
        for v in (0, 1, 2):
            if v > need[a] or v > need[b]:
                break
            if need[a] - v > room[a] or need[b] - v > room[b]:
                continue
            if v and any(value[f] for f in cross[k]):
                break
            value[k] = v
            need[a] -= v
            need[b] -= v
            search(k + 1)
            need[a] += v
            need[b] += v
            value[k] = None
        room[a] += 2
        room[b] += 2

    search(0)
    assert len(found) == 1, '%d solutions' % len(found)
    return [[a, b, v] for (a, b), v in zip(edges, found[0]) if v], 'unique', 0


if __name__ == '__main__':
    main('bridges', solve)
