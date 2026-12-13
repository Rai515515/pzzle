import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/games/core/campaign_level.dart';

void main() {
  Map<String, dynamic> record({Map<String, dynamic>? extra}) => {
    'id': 1,
    'title': 'First Connection',
    'difficulty': 1,
    'objective': 'Connect source to receiver.',
    'par': 2,
    'configuration': <String, dynamic>{'cells': <dynamic>[]},
    'availableActions': <String>['place', 'rotate'],
    'strategy': 'Complete the connected path first.',
    'solution': <dynamic>['place:0', 'rotate:1'],
    'alternateSolutions': <dynamic>[],
    'mechanicTags': <String>['rotation'],
    'expectedFailure': <String>['A disconnected receiver stays dark.'],
    'hints': <String>['Trace the open ports.'],
    ...?extra,
  };

  test('parses the required authored puzzle fields', () {
    final level = CampaignLevel.fromJson(record());
    expect(level.id, 1);
    expect(level.title, 'First Connection');
    expect(level.configuration['cells'], isEmpty);
    expect(level.solution, ['place:0', 'rotate:1']);
    expect(level.hints, ['Trace the open ports.']);
  });

  test('rejects missing objectives and invalid difficulty', () {
    expect(
      () => CampaignLevel.fromJson(record(extra: {'objective': ''})),
      throwsFormatException,
    );
    expect(
      () => CampaignLevel.fromJson(record(extra: {'difficulty': 6})),
      throwsFormatException,
    );
    expect(
      () => CampaignLevel.fromJson(record(extra: {'solution': <dynamic>[]})),
      throwsFormatException,
    );
  });
}
