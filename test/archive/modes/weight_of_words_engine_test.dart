import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/weight_of_words/weight_of_words_engine.dart';

void main() {
  test('a dictionary word with matching mass wins', () {
    final engine = WeightOfWordsEngine(
      {
        'id': 1,
        'tray': ['C', 'A', 'T'],
        'targets': [7],
      },
      {'CAT'},
    );
    var state = engine.initial();
    state = engine.input(state, 'letter:0')!;
    state = engine.input(state, 'letter:1')!;
    expect(engine.input(state, 'letter:1'), isNull);
    state = engine.input(state, 'letter:2')!;
    state = engine.input(state, 'submit')!;
    expect(state.won, isTrue);
  });

  test('wrong word or balance fails at submission', () {
    final engine = WeightOfWordsEngine(
      {
        'id': 2,
        'tray': ['C', 'A', 'T'],
        'targets': [8],
      },
      {'CAT'},
    );
    var state = engine.initial();
    for (var i = 0; i < 3; i++) {
      state = engine.input(state, 'letter:$i')!;
    }
    state = engine.input(state, 'submit')!;
    expect(state.lost, isTrue);
  });

  test(
    'same word is a valid solution on two pans when tray has two copies',
    () {
      final engine = WeightOfWordsEngine(
        {
          'id': 3,
          'tray': ['C', 'A', 'T', 'C', 'A', 'T'],
          'targets': [7, 7],
        },
        {'CAT'},
      );
      var state = engine.initial();
      for (var i = 0; i < 3; i++) {
        state = engine.input(state, 'letter:$i')!;
      }
      state = engine.input(state, 'scale:1')!;
      for (var i = 3; i < 6; i++) {
        state = engine.input(state, 'letter:$i')!;
      }
      state = engine.input(state, 'submit')!;
      expect(state.won, isTrue);
    },
  );
}
