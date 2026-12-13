"""Nonogram: exhaustive row-by-row search proves one picture fits the clues (docs/specs/nonogram.md)."""
from itertools import product
from common import main


def runs(bits):
    return [len(r) for r in ''.join(map(str, bits)).split('0') if r]


def fits(bits, clue):
    """A clue number of -1 is a hidden value: any run length of at least 1."""
    got = runs(bits)
    return len(got) == len(clue) and all(c in (-1, g) for g, c in zip(got, clue))


def possible_prefix(prefix, clue, length):
    got = runs(prefix)
    if len(got) > len(clue):
        return False
    open_run = bool(prefix) and prefix[-1] == 1
    for i, g in enumerate(got):
        c = clue[i]
        if c == -1:
            continue
        if open_run and i == len(got) - 1:
            if g > c:
                return False
        elif g != c:
            return False
    need = sum(max(c, 1) + 1 for c in clue[len(got):])
    return need <= length - len(prefix) + (0 if open_run else 1)


def solve(data):
    rows, cols = data['rows'], data['cols']
    w, h = len(cols), len(rows)
    options = [[b for b in product((0, 1), repeat=w) if fits(b, c)] for c in rows]
    found, grid = [], []

    def search(y):
        if len(found) > 1:
            return
        if y == h:
            if all(fits([r[x] for r in grid], cols[x]) for x in range(w)):
                found.append([v for r in grid for v in r])
            return
        for row in options[y]:
            grid.append(row)
            if all(possible_prefix([r[x] for r in grid], cols[x], h) for x in range(w)):
                search(y + 1)
            grid.pop()

    search(0)
    assert len(found) == 1, '%d solutions' % len(found)
    return [[i, 1] for i, v in enumerate(found[0]) if v], 'unique', 0


if __name__ == '__main__':
    main('nonogram', solve)
