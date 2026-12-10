class CampaignLevel {
  const CampaignLevel({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.objective,
    required this.par,
    required this.configuration,
    required this.availableActions,
    required this.strategy,
    required this.solution,
    required this.alternateSolutions,
    required this.mechanicTags,
    required this.expectedFailure,
    required this.hints,
  });

  final int id;
  final String title;
  final int difficulty;
  final String objective;
  final int par;
  final Map<String, dynamic> configuration;
  final List<String> availableActions;
  final String strategy;
  final List<dynamic> solution;
  final List<dynamic> alternateSolutions;
  final List<String> mechanicTags;
  final List<String> expectedFailure;
  final List<String> hints;

  factory CampaignLevel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final difficulty = json['difficulty'];
    final objective = json['objective'];
    final par = json['par'];
    final configuration = json['configuration'];
    final availableActions = json['availableActions'];
    final strategy = json['strategy'];
    final solution = json['solution'];
    final alternateSolutions = json['alternateSolutions'];
    final mechanicTags = json['mechanicTags'];
    final expectedFailure = json['expectedFailure'];
    final hints = json['hints'];
    if (id is! int ||
        id < 1 ||
        title is! String ||
        title.trim().isEmpty ||
        difficulty is! int ||
        difficulty < 1 ||
        difficulty > 5 ||
        objective is! String ||
        objective.trim().isEmpty ||
        par is! int ||
        par < 1 ||
        configuration is! Map<String, dynamic> ||
        availableActions is! List<dynamic> ||
        availableActions.isEmpty ||
        availableActions.any((action) => action is! String) ||
        strategy is! String ||
        strategy.trim().isEmpty ||
        solution is! List<dynamic> ||
        solution.isEmpty ||
        alternateSolutions is! List<dynamic> ||
        mechanicTags is! List<dynamic> ||
        mechanicTags.isEmpty ||
        mechanicTags.any((tag) => tag is! String) ||
        expectedFailure is! List<dynamic> ||
        expectedFailure.any((failure) => failure is! String) ||
        hints is! List<dynamic> ||
        hints.any((hint) => hint is! String)) {
      throw const FormatException(
        'Campaign level has invalid required fields.',
      );
    }
    return CampaignLevel(
      id: id,
      title: title,
      difficulty: difficulty,
      objective: objective,
      par: par,
      configuration: _freezeMap(configuration),
      availableActions: List.unmodifiable(availableActions.cast<String>()),
      strategy: strategy,
      solution: List.unmodifiable(solution.map(_freezeValue)),
      alternateSolutions: List.unmodifiable(
        alternateSolutions.map(_freezeValue),
      ),
      mechanicTags: List.unmodifiable(mechanicTags.cast<String>()),
      expectedFailure: List.unmodifiable(expectedFailure.cast<String>()),
      hints: List.unmodifiable(hints.cast<String>()),
    );
  }
}

Map<String, dynamic> _freezeMap(Map<String, dynamic> source) =>
    Map.unmodifiable({
      for (final entry in source.entries) entry.key: _freezeValue(entry.value),
    });

dynamic _freezeValue(dynamic value) => switch (value) {
  Map<String, dynamic> map => _freezeMap(map),
  List<dynamic> list => List<dynamic>.unmodifiable(list.map(_freezeValue)),
  _ => value,
};
