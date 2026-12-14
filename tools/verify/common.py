"""File handling shared by the verifiers. Puzzle logic lives in each verifier.

A verifier calls main(game_id, solve) where solve(data) returns
(moves, evidence, par) and raises AssertionError when the board is wrong.
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def main(game, solve):
    write = '--write-solutions' in sys.argv
    path = os.path.join(ROOT, 'assets', 'levels', game + '.json')
    with open(path) as f:
        doc = json.load(f)
    assert doc['game'] == game
    assert [l['id'] for l in doc['levels']] == [1, 2, 3, 4, 5], 'need levels 1..5'
    seen, fixtures = set(), []
    for level in doc['levels']:
        key = json.dumps(level['data'], sort_keys=True)
        assert key not in seen, 'duplicate level %d' % level['id']
        seen.add(key)
        try:
            moves, evidence, par = solve(level['data'])
        except AssertionError as e:
            sys.exit('%s level %d FAILED: %s' % (game, level['id'], e))
        if write:
            level.update(par=par, solution=moves, evidence=evidence)
        assert level['par'] == par, 'level %d par %s != %s' % (level['id'], level['par'], par)
        assert level['evidence'] == evidence, 'level %d evidence' % level['id']
        fixtures.append({'id': level['id'], 'moves': moves, 'evidence': evidence})
        print('%s level %d: %s, %d moves, par %d' % (game, level['id'], evidence, len(moves), par))
    tut = doc['tutorial']
    moves, _, _ = solve(tut['data'])
    if write:
        texts, demo = tut['texts'], tut['demo']
        tut['steps'] = [{'move': m, 'text': texts[min(i, len(texts) - 1)], 'demo': i < demo}
                        for i, m in enumerate(moves)]
        with open(path, 'w') as f:
            f.write(dumps(doc) + '\n')
    out = os.path.join(ROOT, 'test', 'games', game)
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, 'fixtures.json'), 'w') as f:
        f.write(dumps({'levels': fixtures, 'tutorial': {'moves': moves}}) + '\n')


def dumps(value, indent=0):
    """JSON that stays on one line while it fits, for readable level files."""
    flat = json.dumps(value)
    if len(flat) + indent <= 100 or not isinstance(value, (dict, list)) or not value:
        return flat
    pad = ' ' * (indent + 1)
    if isinstance(value, dict):
        body = [pad + json.dumps(k) + ': ' + dumps(v, indent + 1) for k, v in value.items()]
        return '{\n' + ',\n'.join(body) + '\n' + ' ' * indent + '}'
    if all(not isinstance(v, (dict, str)) for v in value):
        return flat
    return '[\n' + ',\n'.join(pad + dumps(v, indent + 1) for v in value) + '\n' + ' ' * indent + ']'


def shortest(start, neighbours, goal):
    """Breadth-first: the fewest moves from start to a goal state, or None.
    neighbours(state) yields (move, next_state)."""
    paths, frontier = {start: []}, [start]
    while frontier:
        nxt = []
        for state in frontier:
            for move, after in neighbours(state):
                if after in paths:
                    continue
                paths[after] = paths[state] + [move]
                if goal(after):
                    return paths[after]
                nxt.append(after)
        frontier = nxt
    return None
