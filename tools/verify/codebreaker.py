"""Code Breaker: a consistent-guess solver shows the code is found in time (docs/specs/codebreaker.md)."""
from itertools import product
from common import main


def score(secret, guess):
    exact = sum(a == b for a, b in zip(secret, guess))
    both = sum(min(secret.count(c), guess.count(c)) for c in set(guess))
    return exact, both - exact


def solve(data):
    n, k, secret = data['length'], data['colours'], data['secret']
    assert len(secret) == n and all(0 <= c < k for c in secret)
    codes = list(product(range(k), repeat=n))
    if not data.get('repeats', True):
        codes = [c for c in codes if len(set(c)) == n]
    assert tuple(secret) in codes
    for g in data.get('history', []):
        assert list(g) != secret
        codes = [c for c in codes if score(c, g) == score(secret, g)]
    if data.get('history_unique'):
        assert codes == [tuple(secret)], '%d codes still fit the clues' % len(codes)
    moves = []
    while True:
        # minimax over the codes still possible (Knuth)
        if len(codes) == 1:
            guess = codes[0]
        elif not moves and not data.get('history'):
            guess = tuple((i // 2) % k for i in range(n)) if data.get('repeats', True) else tuple(range(n))
        else:
            def worst(g):
                buckets = {}
                for c in codes:
                    s = score(c, g)
                    buckets[s] = buckets.get(s, 0) + 1
                return max(buckets.values())
            guess = min(codes[:200], key=worst)
        moves.append(list(guess))
        if list(guess) == secret:
            break
        codes = [c for c in codes if score(c, guess) == score(secret, guess)]
    assert len(moves) + len(data.get('history', [])) <= data['rows'], 'needs too many guesses'
    return moves, 'solvable', len(moves)


if __name__ == '__main__':
    main('codebreaker', solve)
