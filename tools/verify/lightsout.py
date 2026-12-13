"""Lights Out: every press set is tried, so uniqueness is exhaustive (docs/specs/lightsout.md)."""
from common import main


def solve(data):
    rows = data['grid']
    w, h = len(rows[0]), len(rows)
    lit, stones = 0, set()
    for y, row in enumerate(rows):
        assert len(row) == w
        for x, c in enumerate(row):
            i = y * w + x
            if c in '1b':
                lit |= 1 << i
            if c in 'ab':
                stones.add(i)
    masks = {}
    for i in range(w * h):
        if i in stones:
            continue
        x, y = i % w, i // w
        steps = [(0, 0)] + ([(1, 1), (-1, 1), (1, -1), (-1, -1)] if data['shape'] == 'x'
                            else [(1, 0), (-1, 0), (0, 1), (0, -1)])
        m = 0
        for dx, dy in steps:
            nx, ny = x + dx, y + dy
            if data.get('wrap'):
                nx, ny = nx % w, ny % h
            if 0 <= nx < w and 0 <= ny < h:
                m ^= 1 << (ny * w + nx)
        masks[i] = m
    # Gaussian elimination over GF(2), tracking which presses built each row.
    basis = {}
    free = 0
    for i, m in masks.items():
        used = 1 << i
        while m:
            top = m.bit_length() - 1
            if top not in basis:
                basis[top] = (m, used)
                break
            m ^= basis[top][0]
            used ^= basis[top][1]
        else:
            free += 1
    target, presses = lit, 0
    while target:
        top = target.bit_length() - 1
        assert top in basis, 'unsolvable'
        target ^= basis[top][0]
        presses ^= basis[top][1]
    assert free == 0, '%d independent press sets change nothing: not unique' % free
    moves = [i for i in range(w * h) if presses >> i & 1]
    assert moves, 'already dark'
    return moves, 'unique', len(moves)


if __name__ == '__main__':
    main('lightsout', solve)
