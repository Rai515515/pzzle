class WordTile {
  const WordTile(this.index, this.letter);
  final int index;
  final String letter;
}

class WeightState {
  const WeightState({
    required this.levelId,
    required this.tray,
    required this.pans,
    required this.activeScale,
    required this.submitted,
    required this.won,
    required this.lost,
  });
  final int levelId;
  final List<WordTile> tray;
  final List<List<WordTile>> pans;
  final int activeScale;
  final bool submitted, won, lost;
}

class WeightOfWordsEngine {
  WeightOfWordsEngine(Map<String, dynamic> level, Iterable<String> dictionary)
    : levelId = level['id'] as int,
      letters = (level['tray'] as List<dynamic>)
          .cast<String>()
          .map((c) => c.toUpperCase())
          .toList(),
      targets = (level['targets'] as List<dynamic>).cast<int>(),
      words = dictionary
          .map((word) => word.trim().toUpperCase())
          .where((word) => word.isNotEmpty)
          .toSet() {
    if (targets.isEmpty || targets.length > 2) {
      throw const FormatException('Weight levels need one or two scales');
    }
    if (letters.any((letter) => !masses.containsKey(letter))) {
      throw const FormatException('Weight tray contains an unsupported letter');
    }
  }
  final int levelId;
  final List<String> letters;
  final List<int> targets;
  final Set<String> words;

  static const Map<String, int> masses = {
    'A': 1,
    'E': 1,
    'I': 1,
    'O': 1,
    'U': 1,
    'L': 2,
    'N': 2,
    'R': 2,
    'S': 2,
    'T': 2,
    'D': 3,
    'G': 3,
    'H': 3,
    'M': 3,
    'P': 3,
    'B': 4,
    'C': 4,
    'F': 4,
    'K': 4,
    'W': 4,
    'Y': 4,
    'V': 4,
    'J': 5,
    'Q': 5,
    'X': 5,
    'Z': 5,
  };

  WeightState initial() => WeightState(
    levelId: levelId,
    tray: List.unmodifiable([
      for (var i = 0; i < letters.length; i++) WordTile(i, letters[i]),
    ]),
    pans: List.unmodifiable([for (var _ in targets) const <WordTile>[]]),
    activeScale: 0,
    submitted: false,
    won: false,
    lost: false,
  );

  static int wordMass(String word) =>
      word.split('').fold(0, (sum, letter) => sum + (masses[letter] ?? 0));
  int mass(String word) => wordMass(word);

  WeightState? input(WeightState state, String command) {
    if (state.submitted) return null;
    if (command.startsWith('scale:')) {
      final index = int.tryParse(command.substring(6));
      if (index == null || index < 0 || index >= targets.length) return null;
      return _copy(state, activeScale: index);
    }
    if (command.startsWith('letter:')) {
      final index = int.tryParse(command.substring(7));
      if (index == null) return null;
      WordTile? tile;
      for (final candidate in state.tray) {
        if (candidate.index == index) {
          tile = candidate;
          break;
        }
      }
      if (tile == null) return null;
      final tray = [...state.tray]..removeWhere((item) => item.index == index);
      final pans = state.pans.map((pan) => [...pan]).toList();
      pans[state.activeScale].add(tile);
      return _copy(state, tray: tray, pans: pans);
    }
    if (command == 'remove') {
      final pans = state.pans.map((pan) => [...pan]).toList();
      if (pans[state.activeScale].isEmpty) return null;
      final tile = pans[state.activeScale].removeLast();
      final tray = [...state.tray, tile]
        ..sort((a, b) => a.index.compareTo(b.index));
      return _copy(state, tray: tray, pans: pans);
    }
    if (command == 'submit') {
      final valid =
          state.pans.length == targets.length &&
          List.generate(targets.length, (i) {
            final word = state.pans[i].map((tile) => tile.letter).join();
            return words.contains(word) && mass(word) == targets[i];
          }).every((ok) => ok);
      return _copy(state, submitted: true, won: valid, lost: !valid);
    }
    return null;
  }

  WeightState _copy(
    WeightState state, {
    List<WordTile>? tray,
    List<List<WordTile>>? pans,
    int? activeScale,
    bool? submitted,
    bool? won,
    bool? lost,
  }) => WeightState(
    levelId: levelId,
    tray: List.unmodifiable(tray ?? state.tray),
    pans: List.unmodifiable(
      (pans ?? state.pans).map(List<WordTile>.unmodifiable),
    ),
    activeScale: activeScale ?? state.activeScale,
    submitted: submitted ?? state.submitted,
    won: won ?? state.won,
    lost: lost ?? state.lost,
  );
}
