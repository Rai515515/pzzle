class LevelData {
  const LevelData({
    required this.id,
    required this.title,
    required this.concept,
    required this.par,
    required this.data,
    required this.solution,
    required this.evidence,
  });

  factory LevelData.fromJson(Map<String, dynamic> j) => LevelData(
    id: j['id'] as int,
    title: j['title'] as String,
    concept: j['concept'] as String,
    par: j['par'] as int,
    data: j['data'] as Map<String, dynamic>,
    solution: j['solution'] as List<dynamic>,
    evidence: j['evidence'] as String,
  );

  final int id;
  final String title;
  final String concept;
  final int par;
  final Map<String, dynamic> data;
  final List<dynamic> solution;
  final String evidence;
}

class TutorialStep {
  const TutorialStep(this.move, this.text, {required this.demo});
  final Object? move;
  final String text;
  final bool demo;
}

class TutorialData {
  const TutorialData(this.data, this.steps);
  factory TutorialData.fromJson(Map<String, dynamic> j) =>
      TutorialData(j['data'] as Map<String, dynamic>, [
        for (final s in (j['steps'] as List).cast<Map<String, dynamic>>())
          TutorialStep(s['move'], s['text'] as String, demo: s['demo'] as bool),
      ]);
  final Map<String, dynamic> data;
  final List<TutorialStep> steps;
}

class GamePack {
  const GamePack(this.game, this.tutorial, this.levels);
  factory GamePack.fromJson(Map<String, dynamic> j) => GamePack(
    j['game'] as String,
    TutorialData.fromJson(j['tutorial'] as Map<String, dynamic>),
    [
      for (final l in j['levels'] as List)
        LevelData.fromJson(l as Map<String, dynamic>),
    ],
  );
  final String game;
  final TutorialData tutorial;
  final List<LevelData> levels;
}
