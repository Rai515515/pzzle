import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/core/game_ui.dart';
import 'package:pzzle/core/level.dart';
import 'package:pzzle/core/session.dart';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Replays the Python verifier's solutions through the Dart engine: every
/// move must be legal and the rule check must accept the final state.
void crossCheck<S, M>(GameUi<S, M> ui, String id) {
  final pack = GamePack.fromJson(_json('assets/levels/$id.json'));
  final fixtures = _json('test/games/$id/fixtures.json');
  final engine = ui.engine;

  S replay(Map<String, dynamic> data, List<dynamic> moves) {
    var state = engine.load(data);
    expect(engine.isSolved(state), isFalse, reason: 'starts already solved');
    for (var i = 0; i < moves.length; i++) {
      final next = engine.apply(state, engine.decodeMove(moves[i]));
      expect(
        next,
        isNotNull,
        reason: 'move $i (${jsonEncode(moves[i])}) rejected',
      );
      state = next as S;
    }
    return state;
  }

  test('$id: five distinct levels', () {
    expect(ui.id, id);
    expect(pack.game, id);
    expect([for (final l in pack.levels) l.id], [1, 2, 3, 4, 5]);
    expect({for (final l in pack.levels) jsonEncode(l.data)}.length, 5);
    expect({for (final l in pack.levels) l.concept}.length, 5);
  });

  for (final level in pack.levels) {
    test(
      '$id level ${level.id}: verifier and stored solutions win in Dart',
      () {
        final fixture = (fixtures['levels'] as List)
            .cast<Map<String, dynamic>>()
            .singleWhere((l) => l['id'] == level.id);
        expect(
          engine.isSolved(replay(level.data, fixture['moves'] as List)),
          isTrue,
        );
        expect(engine.isSolved(replay(level.data, level.solution)), isTrue);
        expect(level.evidence, fixture['evidence']);
        if (ui.kind == GameKind.moves) {
          expect(level.par, greaterThan(0));
          expect(level.solution.length, level.par);
        }
      },
    );

    test('$id level ${level.id}: hints alone reach the goal', () {
      final session = Session(engine, level.data, level.solution);
      for (var i = 0; i < 600 && !session.solved; i++) {
        final hint = session.hint();
        expect(hint, isNotNull);
        final move = hint!.move;
        if (move == null) {
          session.undo();
        } else {
          expect(session.play(move), isTrue, reason: 'hinted move was illegal');
        }
      }
      expect(session.solved, isTrue);
    });
  }

  test('$id: tutorial steps are playable', () {
    final steps = pack.tutorial.steps;
    expect(steps, isNotEmpty);
    expect(steps.first.demo, isTrue);
    expect(steps.any((s) => !s.demo), isTrue);
    expect(
      steps.every((s) => s.text.length <= 48),
      isTrue,
      reason: 'tutorial text too long',
    );
    replay(pack.tutorial.data, [for (final s in steps) s.move]);
  });
}
