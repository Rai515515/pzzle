"""Light Up (Akari): backtracking over bulb/no-bulb counts solutions (docs/specs/lightup.md)."""
from common import main


def solve(data):
    rows = data['grid']
    w, h = len(rows[0]), len(rows)
    text = ''.join(rows)
    white = [i for i, c in enumerate(text) if c == '.']

    def around(i):
        x, y = i % w, i // w
        return [b * w + a for a, b in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)) if 0 <= a < w and 0 <= b < h]

    def seen(i):
        out = []
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            x, y = i % w + dx, i // w + dy
            while 0 <= x < w and 0 <= y < h and text[y * w + x] == '.':
                out.append(y * w + x)
                x, y = x + dx, y + dy
        return out

    sight = {i: seen(i) for i in white}
    numbers = {i: int(c) for i, c in enumerate(text) if c.isdigit()}
    near = {n: [j for j in around(n) if text[j] == '.'] for n in numbers}
    found = []

    def propagate(state):
        """state[i]: 1 bulb, 0 no bulb. Returns False on contradiction."""
        while True:
            changed = False

            def set_(i, v):
                nonlocal changed
                if i in state:
                    return state[i] == v
                state[i] = v
                changed = True
                return all(set_(j, 0) for j in sight[i]) if v else True

            for n, k in numbers.items():
                on = sum(state.get(j) == 1 for j in near[n])
                free = [j for j in near[n] if j not in state]
                if on > k or on + len(free) < k:
                    return False
                if free and (on == k or on + len(free) == k):
                    for j in free:
                        if not set_(j, 0 if on == k else 1):
                            return False
            for i in white:
                if state.get(i) == 1 or any(state.get(j) == 1 for j in sight[i]):
                    continue
                can = [j for j in [i] + sight[i] if j not in state]
                if not can:
                    return False
                if len(can) == 1 and not set_(can[0], 1):
                    return False
            if not changed:
                return True

    def search(state):
        if len(found) > 1 or not propagate(state):
            return
        open_ = [i for i in white if i not in state]
        if not open_:
            found.append([i for i in white if state[i]])
            return
        i = max(open_, key=lambda c: sum(c in v for v in near.values()) * 100 + len(sight[c]))
        for v in (1, 0):
            trial = dict(state)
            trial[i] = v
            if v:
                if any(trial.get(j) == 1 for j in sight[i]):
                    continue
                for j in sight[i]:
                    trial[j] = 0
            search(trial)

    search({})
    assert len(found) == 1, '%d solutions' % len(found)
    return [[i, 1] for i in found[0]], 'unique', 0


if __name__ == '__main__':
    main('lightup', solve)
