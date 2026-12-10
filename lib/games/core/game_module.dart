import 'package:flutter/material.dart';

import 'campaign_level.dart';

abstract class GameModule<S> {
  String get id;
  String get title;
  String get tagline;
  String get mechanicSummary;
  Color get accent;
  IconData get icon;
  IndependentCampaignVerifier get verifier;
  InteractiveTutorial<S> get tutorial;

  S initial(CampaignLevel level);
  S? applyInput(S state, Object input);
  bool isWon(S state);
  bool isLost(S state);
  int actionCount(S state);
  Widget buildBoard(
    BuildContext context,
    S state,
    ValueChanged<Object> onInput,
  );
  String explainFailure(S state);
}

abstract interface class IndependentCampaignVerifier {
  bool validate(CampaignLevel level);
  bool verifyWitness(CampaignLevel level);
}

class TutorialBeat {
  const TutorialBeat({
    required this.title,
    required this.prompt,
    required this.actionLabel,
  });
  final String title;
  final String prompt;
  final String actionLabel;
}

abstract interface class InteractiveTutorial<S> {
  List<TutorialBeat> get beats;
  int confirmedBeat(S state);
}
