import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/games/core/campaign_level.dart';
import 'package:pzzle/archive/games/switchyard/switchyard_engine.dart';
import 'package:pzzle/archive/games/switchyard/switchyard_verifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<CampaignLevel> levels;
  const verifier = SwitchyardVerifier();

  setUpAll(() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/archive/campaigns/switchyard.json'),
    ) as Map<String, dynamic>;
    levels = (json['levels'] as List<dynamic>)
        .map((level) => CampaignLevel.fromJson(level as Map<String, dynamic>))
        .toList();
  });

  test(
    'all five authored configurations validate and all witnesses replay',
    () {
      expect(levels, hasLength(5));
      for (final level in levels) {
        expect(verifier.validate(level), isTrue, reason: level.title);
        expect(verifier.verifyWitness(level), isTrue, reason: level.title);
        expect(level.solution, hasLength(level.par), reason: level.title);
        for (final alternative in level.alternateSolutions) {
          expect(
            verifier.verifyWitness(
              level,
              actions: alternative as List<dynamic>,
            ),
            isTrue,
            reason: '${level.title} alternative',
          );
        }
        var state = SwitchyardEngine(level.configuration).initial();
        for (final action in level.solution.cast<String>()) {
          state = SwitchyardEngine(level.configuration).input(state, action)!;
          expect(state.lost, isFalse, reason: '${level.title}: $action');
        }
        expect(state.won, isTrue, reason: level.title);
        expect(state.actions, level.par, reason: level.title);
      }
    },
  );

  test('invalid actions are rejected and a crossing collision loses', () {
    final level = levels[1];
    var state = SwitchyardEngine(level.configuration).initial();
    final engine = SwitchyardEngine(level.configuration);
    expect(engine.input(state, 'rotate:not-a-track'), isNull);
    state = engine.input(state, 'dispatch')!;
    state = engine.input(state, 'dispatch')!;
    expect(state.lost, isFalse);
    state = engine.input(state, 'dispatch')!;
    state = engine.input(state, 'dispatch')!;
    expect(state.won, isTrue);

    final collisionConfig =
        jsonDecode(jsonEncode(level.configuration)) as Map<String, dynamic>;
    final trains = collisionConfig['trains'] as List<dynamic>;
    (trains[0] as Map<String, dynamic>)['start'] = 'red_1';
    final unsafe = SwitchyardEngine(collisionConfig);
    var unsafeState = unsafe.initial();
    unsafeState = unsafe.input(unsafeState, 'dispatch')!;
    expect(unsafeState.lost, isTrue);
    expect(unsafeState.failure, contains('same track cell'));
  });

  test(
    'signals prevent a junction conflict only when one train is delayed',
    () {
      final engine = SwitchyardEngine(levels[3].configuration);
      var state = engine.initial();
      state = engine.input(state, 'dispatch')!;
      expect(state.lost, isFalse);
      state = engine.input(state, 'dispatch')!;
      expect(state.lost, isTrue);
      expect(state.failure, contains('same track cell'));
    },
  );

  test('initial layout collections cannot be mutated by a caller', () {
    final state = SwitchyardEngine(levels.first.configuration).initial();
    expect(() => state.rotations['middle'] = 3, throwsUnsupportedError);
    expect(() => state.trains.clear(), throwsUnsupportedError);
    expect(() => state.layout.tiles.clear(), throwsUnsupportedError);
  });
}
