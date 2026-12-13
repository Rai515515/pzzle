import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/games/core/campaign_level.dart';
import 'package:pzzle/archive/games/core/campaign_verifier.dart';
import 'package:pzzle/archive/games/core/game_module.dart';
import 'package:pzzle/archive/games/core/game_session.dart';

void main() {
  const level = CampaignLevel(
    id: 1,
    title: 'Test',
    difficulty: 1,
    objective: 'Reach 2.',
    par: 2,
    configuration: const {},
    availableActions: ['step'],
    strategy: 'Step twice.',
    solution: ['step', 'step'],
    alternateSolutions: [],
    mechanicTags: ['steps'],
    expectedFailure: [],
    hints: const [],
  );

  test('session rejects illegal input, supports undo and resets exactly', () {
    final session = GameSession(module: _CounterGame(), level: level);
    expect(session.apply('bad'), isFalse);
    expect(session.apply('step'), isTrue);
    expect(session.state, 1);
    expect(session.actionCount, 1);
    expect(session.undo(), isTrue);
    expect(session.state, 0);
    expect(session.canUndo, isFalse);
    session.apply('step');
    session.apply('step');
    expect(session.isTerminal, isTrue);
    expect(session.apply('step'), isFalse);
    session.reset();
    expect(session.state, 0);
    expect(session.actionCount, 0);
  });
}

class _CounterGame extends GameModule<int> {
  @override
  IndependentCampaignVerifier get verifier => _FakeVerifier();
  @override
  InteractiveTutorial<int> get tutorial => _FakeTutorial();
  @override
  String get id => 'test';
  @override
  String get title => 'Test';
  @override
  String get tagline => 'Counter';
  @override
  String get mechanicSummary => 'Increment a number';
  @override
  Color get accent => Colors.teal;
  @override
  IconData get icon => Icons.numbers;
  @override
  int initial(CampaignLevel level) => 0;
  @override
  int? applyInput(CampaignLevel level, int state, Object input) =>
      input == 'step' ? state + 1 : null;
  @override
  bool isWon(int state) => state == 2;
  @override
  bool isLost(int state) => state > 2;
  @override
  int actionCount(int state) => state;
  @override
  Widget buildBoard(
    BuildContext context,
    int state,
    ValueChanged<Object> onInput,
  ) => const SizedBox();
  @override
  String explainFailure(int state) => 'Too far';
  @override
  String explainInvalid(int state, Object input) => 'Invalid';
}

class _FakeVerifier implements IndependentCampaignVerifier {
  @override
  bool validate(CampaignLevel level) => true;
  @override
  bool verifyWitness(CampaignLevel level, {List<dynamic>? actions}) => true;
}

class _FakeTutorial implements InteractiveTutorial<int> {
  @override
  List<TutorialBeat> get beats => const [];
  @override
  Object? get demonstrationAction => null;
  @override
  bool isSatisfied(int state, int beatIndex) => false;
}
