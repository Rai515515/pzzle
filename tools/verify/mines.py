"""Minesweeper: proves the board clears by logic alone, with no guess (docs/specs/mines.md)."""
from math import comb
from common import main


def neighbours(i, w, h, holes):
    x, y = i % w, i // w
    return [b * w + a for a in (x - 1, x, x + 1) for b in (y - 1, y, y + 1)
            if 0 <= a < w and 0 <= b < h and (a, b) != (x, y) and b * w + a not in holes]


def certain(constraints, hidden, left):
    """Cells that are safe / mined in EVERY layout consistent with what is shown."""
    frontier = sorted({c for cells, _ in constraints for c in cells})
    rest = [c for c in hidden if c not in set(frontier)]
    watch = {c: [k for k, (cells, _) in enumerate(constraints) if c in cells] for c in frontier}
    need = [n for _, n in constraints]
    open_ = [len(cells) for cells, _ in constraints]
    value, can = {}, {c: set() for c in frontier}
    rest_counts = set()
    budget = [0]

    def walk(k, used):
        budget[0] += 1
        assert budget[0] < 3000000, 'board too large to prove'
        if k == len(frontier):
            spare = left - used
            if 0 <= spare <= len(rest):
                for c in frontier:
                    can[c].add(value[c])
                rest_counts.add(spare)
            return
        c = frontier[k]
        for v in (0, 1):
            ok = used + v <= left
            for j in watch[c]:
                need[j] -= v
                open_[j] -= 1
                ok = ok and 0 <= need[j] <= open_[j]
            if ok:
                value[c] = v
                walk(k + 1, used + v)
            for j in watch[c]:
                need[j] += v
                open_[j] += 1

    walk(0, 0)
    safe = [c for c in frontier if can[c] == {0}]
    mined = [c for c in frontier if can[c] == {1}]
    if rest_counts == {0}:
        safe += rest
    if rest and rest_counts == {len(rest)}:
        mined += rest
    return safe, mined


def solve(data):
    w, h = data['w'], data['h']
    holes, mines = set(data.get('holes', [])), set(data['mines'])
    assert not mines & holes and not mines & set(data['open'])
    safe_total = w * h - len(holes) - len(mines)
    shown, known, moves = set(), set(), []

    def number(i):
        return sum(j in mines for j in neighbours(i, w, h, holes))

    def reveal(i):
        stack = [i]
        while stack:
            c = stack.pop()
            if c in shown:
                continue
            shown.add(c)
            if number(c) == 0:
                stack += neighbours(c, w, h, holes)

    for i in data['open']:
        reveal(i)
    assert len(shown) < safe_total, 'already cleared'
    while len(shown) < safe_total:
        hidden = [i for i in range(w * h) if i not in shown and i not in holes and i not in known]
        constraints = []
        for i in shown:
            cells = tuple(j for j in neighbours(i, w, h, holes) if j not in shown and j not in known)
            if cells:
                n = number(i) - sum(j in known for j in neighbours(i, w, h, holes))
                constraints.append((cells, n))
        safe, mined = certain(constraints, hidden, len(mines) - len(known))
        assert safe or mined, 'a guess is needed'
        assert not set(safe) & mines and set(mined) <= mines, 'solver error'
        known.update(mined)
        for c in safe:
            if c not in shown:
                moves.append([c, 0])
                reveal(c)
    return moves, 'unique', 0


if __name__ == '__main__':
    main('mines', solve)
