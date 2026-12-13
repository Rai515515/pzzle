"""Block Fit: exact-cover search counts every way to tile the board (docs/specs/blockfit.md)."""
from common import main


def norm(cells):
    mx, my = min(x for x, _ in cells), min(y for _, y in cells)
    return tuple(sorted((x - mx, y - my) for x, y in cells))


def turns(cells, rotate):
    out = {}
    cur = norm(cells)
    for r in range(4 if rotate else 1):
        out.setdefault(cur, r)
        cur = norm([(-y, x) for x, y in cur])
    return out


def solve(data):
    rows = data['board']
    w = len(rows[0])
    board = {(x, y) for y, r in enumerate(rows) for x, c in enumerate(r) if c == '#'}
    pieces = [norm(p) for p in data['pieces']]
    assert sum(map(len, pieces)) == len(board), 'piece area differs from board'
    options = [turns(p, data.get('rotate', False)) for p in pieces]
    kinds = [frozenset(o) for o in options]  # identical pieces are interchangeable
    found, shapes = [], set()

    def search(free, left, placed):
        if len(shapes) > 1:
            return
        if not free:
            key = frozenset((kinds[p], cells) for p, _, cells in placed)
            if key not in shapes:
                shapes.add(key)
                found.append(list(placed))
            return
        tx, ty = min(free, key=lambda c: (c[1], c[0]))
        tried = set()
        for p in left:
            if kinds[p] in tried:
                continue
            tried.add(kinds[p])
            for shape, r in options[p].items():
                ax, ay = min(shape, key=lambda c: (c[1], c[0]))
                cells = frozenset((x - ax + tx, y - ay + ty) for x, y in shape)
                if cells <= free:
                    origin = (ty - ay) * w + (tx - ax)
                    placed.append((p, (origin, r), cells))
                    search(free - cells, [q for q in left if q != p], placed)
                    placed.pop()

    search(frozenset(board), list(range(len(pieces))), [])
    assert len(shapes) == 1, '%d tilings' % len(shapes)
    moves = [[p, o, r] for p, (o, r), _ in found[0]]
    return moves, 'unique', 0


if __name__ == '__main__':
    main('blockfit', solve)
