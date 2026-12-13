import '../../lib/archive/modes/weight_of_words/weight_of_words_engine.dart';

int? solveWeightOfWords(Map<String, dynamic> level, Set<String> dictionary) {
  final tray = (level['tray'] as List<dynamic>)
      .cast<String>()
      .join()
      .toUpperCase();
  final targets = (level['targets'] as List<dynamic>).cast<int>();
  final mass = WeightOfWordsEngine.masses;
  final candidates = <List<String>>[];
  for (final target in targets) {
    candidates.add(
      dictionary
          .map((word) => word.toUpperCase())
          .where(
            (word) =>
                word.isNotEmpty &&
                word.split('').every(mass.containsKey) &&
                word.split('').fold(0, (sum, c) => sum + mass[c]!) == target &&
                _fits(word, tray),
          )
          .toList(),
    );
  }
  if (candidates.any((words) => words.isEmpty)) return null;
  var best = 1 << 30;
  void assign(int scale, Map<String, int> available, int used) {
    if (scale == targets.length) {
      final actions =
          used + (targets.length - 1) + 1; // select other pans, then submit
      if (actions < best) best = actions;
      return;
    }
    for (final word in candidates[scale]) {
      final counts = _counts(word);
      if (counts.entries.any(
        (entry) => (available[entry.key] ?? 0) < entry.value,
      ))
        continue;
      final rest = Map<String, int>.of(available);
      counts.forEach((letter, count) => rest[letter] = rest[letter]! - count);
      assign(scale + 1, rest, used + word.length);
    }
  }

  assign(0, _counts(tray), 0);
  return best == 1 << 30 ? null : best;
}

bool _fits(String word, String tray) {
  final available = _counts(tray), needed = _counts(word);
  return needed.entries.every(
    (entry) => (available[entry.key] ?? 0) >= entry.value,
  );
}

Map<String, int> _counts(String word) {
  final result = <String, int>{};
  for (final letter in word.split('')) {
    result[letter] = (result[letter] ?? 0) + 1;
  }
  return result;
}
