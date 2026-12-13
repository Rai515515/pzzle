"""Flow: exhaustive depth-first search counts full-board solutions (docs/specs/flow.md)."""
from common import main


def neighbours(w, h, walls):
    out = []
    for i in range(w * h):
        x, y = i % w, i // w
        out.append([ny * w + nx for nx, ny in ((x, y - 1), (x + 1, y), (x, y + 1), (x - 1, y))
                    if 0 <= nx < w and 0 <= ny < h and ny * w + nx not in walls])
    return out


def solutions(data, limit=2):
    w, h, pairs = data['w'], data['h'], data['pairs']
    walls = set(data.get('walls', []))
    nb = neighbours(w, h, walls)
    ends = [c for p in pairs for c in p]
    assert len(set(ends)) == len(ends) and not walls & set(ends), 'bad endpoints'
    used = walls | set(ends)
    paths = [[p[0]] for p in pairs]
    found = []

    def viable(k):
        head = paths[k][-1]
        live = {head} | {c for j in range(k, len(pairs)) for c in pairs[j] if j > k} | {pairs[k][1]}
        for i in range(w * h):
            if i not in used and sum(1 for j in nb[i] if j not in used or j in live) < 2:
                return False
        for j in range(k, len(pairs)):
            a = head if j == k else pairs[j][0]
            b = pairs[j][1]
            seen, stack = {a}, [a]
            while stack:
                c = stack.pop()
                if b in nb[c]:
                    break
                for d in nb[c]:
                    if d not in used and d not in seen:
                        seen.add(d)
                        stack.append(d)
            else:
                return False
        return True

    def step(k):
        head, goal = paths[k][-1], pairs[k][1]
        for n in nb[head]:
            if len(found) >= limit:
                return
            if n == goal:
                paths[k].append(n)
                if k + 1 < len(pairs):
                    if viable(k + 1):
                        step(k + 1)
                elif len(used) == w * h:
                    found.append([[j] + list(p) for j, p in enumerate(paths)])
                paths[k].pop()
            elif n not in used:
                used.add(n)
                paths[k].append(n)
                if viable(k):
                    step(k)
                paths[k].pop()
                used.discard(n)

    step(0)
    return found


def solve(data):
    found = solutions(data)
    assert found, 'unsolvable'
    assert len(found) == 1, 'more than one full-board solution'
    return found[0], 'unique', len(data['pairs'])


if __name__ == '__main__':
    main('flow', solve)
