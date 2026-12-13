import 'dart:convert';

import 'campaign_loader.dart';
import 'game_module.dart';

class CampaignAuditResult {
  const CampaignAuditResult(this.levelCount, this.errors);
  final int levelCount;
  final List<String> errors;
  bool get isValid => errors.isEmpty && levelCount == 100;
}

class CampaignAuditor {
  const CampaignAuditor(this.loader);
  final CampaignLoader loader;

  Future<CampaignAuditResult> audit(List<GameModule<dynamic>> modules) async {
    final errors = <String>[];
    final ids = modules.map((module) => module.id).toSet();
    if (modules.length != 20 || ids.length != 20) {
      errors.add('Expected 20 game modules with unique stable IDs.');
    }
    var count = 0;
    final fingerprints = <String, String>{};
    for (final module in modules) {
      try {
        final levels = await loader.load(module.id);
        count += levels.length;
        if (levels.length != 5) {
          errors.add('${module.id} must have exactly five levels.');
        }
        for (final level in levels) {
          if (!module.verifier.validate(level)) {
            errors.add(
              '${module.id}/${level.id}: independent validation failed.',
            );
          }
          if (!module.verifier.verifyWitness(level)) {
            errors.add('${module.id}/${level.id}: solution witness failed.');
          }
          for (var i = 0; i < level.alternateSolutions.length; i++) {
            final alternative = level.alternateSolutions[i];
            if (alternative is! List<dynamic> ||
                !module.verifier.verifyWitness(level, actions: alternative)) {
              errors.add(
                '${module.id}/${level.id}: alternative witness ${i + 1} failed.',
              );
            }
          }
          final fingerprint = jsonEncode(_sorted(level.configuration));
          final key = '${module.id}:$fingerprint';
          final previous = fingerprints[key];
          if (previous != null) {
            errors.add(
              '${module.id}/${level.id}: exact duplicate of $previous.',
            );
          } else {
            fingerprints[key] = '${module.id}/${level.id}';
          }
        }
      } on Object catch (error) {
        errors.add('${module.id}: campaign audit threw $error.');
      }
    }
    if (count != 100) errors.add('Expected 100 active levels; found $count.');
    return CampaignAuditResult(count, List.unmodifiable(errors));
  }
}

dynamic _sorted(dynamic value) => switch (value) {
  Map<String, dynamic> map => {
    for (final key in (map.keys.toList()..sort())) key: _sorted(map[key]),
  },
  List<dynamic> list => list.map(_sorted).toList(),
  _ => value,
};
