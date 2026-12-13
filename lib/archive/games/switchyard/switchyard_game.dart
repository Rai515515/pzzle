import 'package:material_ui/material_ui.dart';

import '../core/campaign_level.dart';
import '../core/campaign_verifier.dart';
import '../core/game_module.dart';
import 'switchyard_board.dart';
import 'switchyard_engine.dart';
import 'switchyard_verifier.dart';

class SwitchyardGame extends GameModule<SwitchyardState> {
  @override
  String get id => 'switchyard';
  @override
  String get title => 'Switchyard';
  @override
  String get tagline => 'Route the little railway';
  @override
  String get mechanicSummary =>
      'Rotate rails and schedule trains through shared junctions.';
  @override
  Color get accent => const Color(0xffe9a45b);
  @override
  IconData get icon => Icons.train_outlined;
  @override
  IndependentCampaignVerifier get verifier => const SwitchyardVerifier();
  @override
  InteractiveTutorial<SwitchyardState> get tutorial =>
      const _SwitchyardTutorial();

  @override
  SwitchyardState initial(CampaignLevel level) =>
      SwitchyardEngine(level.configuration).initial();

  @override
  SwitchyardState? applyInput(
    CampaignLevel level,
    SwitchyardState state,
    Object input,
  ) => SwitchyardEngine(level.configuration).input(state, input);

  @override
  bool isWon(SwitchyardState state) => state.won;
  @override
  bool isLost(SwitchyardState state) => state.lost;
  @override
  int actionCount(SwitchyardState state) => state.actions;
  @override
  String explainFailure(SwitchyardState state) =>
      state.failure ?? 'A train cannot continue on this route.';
  @override
  String explainInvalid(SwitchyardState state, Object input) =>
      'That track, signal, or junction is not available for this action.';

  @override
  Widget buildBoard(
    BuildContext context,
    SwitchyardState state,
    ValueChanged<Object> onInput,
  ) => SwitchyardBoard(state: state, onInput: onInput);
}

class _SwitchyardTutorial implements InteractiveTutorial<SwitchyardState> {
  const _SwitchyardTutorial();
  @override
  Object get demonstrationAction => 'rotate:middle';
  @override
  List<TutorialBeat> get beats => const [
    TutorialBeat(
      title: 'A clear route',
      prompt: 'A train can only move where both rail ends connect.',
      actionLabel: 'Watch the middle piece turn into line.',
    ),
    TutorialBeat(
      title: 'Your turn',
      prompt: 'Rotate the highlighted middle track to connect the rails.',
      actionLabel: 'Tap “Rotate middle”.',
    ),
    TutorialBeat(
      title: 'Send the train',
      prompt: 'Dispatch twice to bring red to its matching platform.',
      actionLabel: 'Tap Dispatch two times.',
    ),
  ];

  @override
  bool isSatisfied(SwitchyardState state, int beatIndex) => switch (beatIndex) {
    0 => false,
    1 => state.rotations['middle'] == 1,
    2 => state.won,
    _ => true,
  };
}
