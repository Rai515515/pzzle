import 'dart:convert';

import 'package:flutter/services.dart';

import 'campaign_level.dart';

class CampaignLoader {
  CampaignLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<CampaignLevel>> load(String gameId) async {
    final raw = await _bundle.loadString(
      'assets/archive/campaigns/$gameId.json',
    );
    final document = jsonDecode(raw);
    if (document is! Map<String, dynamic> || document['gameId'] != gameId) {
      throw FormatException('Campaign identity does not match "$gameId".');
    }
    final rawLevels = document['levels'];
    if (rawLevels is! List<dynamic> || rawLevels.length != 5) {
      throw FormatException(
        'Campaign "$gameId" must contain exactly 5 levels.',
      );
    }
    final levels = rawLevels
        .map((level) {
          if (level is! Map<String, dynamic>) {
            throw FormatException(
              'Campaign "$gameId" contains a non-object level.',
            );
          }
          return CampaignLevel.fromJson(level);
        })
        .toList(growable: false);
    for (var i = 0; i < levels.length; i++) {
      if (levels[i].id != i + 1) {
        throw FormatException(
          'Campaign "$gameId" level IDs must be 1 through 5.',
        );
      }
    }
    return List.unmodifiable(levels);
  }
}
