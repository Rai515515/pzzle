import 'campaign_level.dart';

abstract interface class IndependentCampaignVerifier {
  bool validate(CampaignLevel level);
  bool verifyWitness(CampaignLevel level, {List<dynamic>? actions});
}
