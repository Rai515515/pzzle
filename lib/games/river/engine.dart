import '../../core/engine.dart';
import '../../core/search.dart';

class RiverState {
  const RiverState({
    required this.rule,
    required this.kinds,
    required this.names,
    required this.boat,
    required this.rowers,
    required this.apart,
    required this.weights,
    required this.limit,
    required this.across,
    required this.far,
  });

  /// 'guard', 'outnumber', 'couples' or 'weight'.
  final String rule;

  /// One letter per traveller. In 'couples' a wife is her husband's lowercase.
  final String kinds;
  final List<String> names;
  final int boat;
  final String rowers;
  final List<String> apart;
  final List<int> weights;
  final int limit;

  /// Bit i set when traveller i is on the far bank.
  final int across;

  /// Whether the boat is on the far bank.
  final bool far;

  int get everyone => (1 << kinds.length) - 1;
  int get here => far ? across : everyone & ~across;

  RiverState moved(int group) => RiverState(
    rule: rule,
    kinds: kinds,
    names: names,
    boat: boat,
    rowers: rowers,
    apart: apart,
    weights: weights,
    limit: limit,
    across: across ^ group,
    far: !far,
  );

  Iterable<String> who(int group) => [
    for (var i = 0; i < kinds.length; i++)
      if (group >> i & 1 == 1) kinds[i],
  ];

  /// Whether this group may be left together.
  bool safe(int group) {
    final g = who(group).toList();
    switch (rule) {
      case 'guard':
        if (g.any(rowers.contains)) return true;
        return !apart.any((p) => g.contains(p[0]) && g.contains(p[1]));
      case 'outnumber':
        final m = g.where((k) => k == 'M').length;
        return m == 0 || m >= g.length - m;
      case 'couples':
        final husbands = g.where((k) => k == k.toUpperCase()).toList();
        return husbands.isEmpty ||
            g
                .where((k) => k != k.toUpperCase())
                .every((w) => husbands.contains(w.toUpperCase()));
      default:
        return true;
    }
  }

  /// Why [group] cannot cross now, or null if it can.
  bool canCross(int group) {
    if (group <= 0 || group & ~here != 0) return false;
    final g = who(group).toList();
    if (g.length > boat || !g.any(rowers.contains)) return false;
    var weight = 0;
    for (var i = 0; i < kinds.length; i++) {
      if (group >> i & 1 == 1 && weights.isNotEmpty) weight += weights[i];
    }
    if (limit > 0 && weight > limit) return false;
    if (rule != 'guard' && !safe(group)) return false;
    final after = across ^ group;
    return safe(after) && safe(everyone & ~after);
  }
}

/// A move is the set of travellers in the boat, as bits.
class RiverEngine extends PuzzleEngine<RiverState, int> {
  const RiverEngine();

  @override
  RiverState load(Map<String, dynamic> data) => RiverState(
    rule: data['rule'] as String,
    kinds: data['kinds'] as String,
    names: (data['names'] as List).cast<String>(),
    boat: data['boat'] as int,
    rowers: data['rowers'] as String,
    apart: (data['apart'] as List? ?? const []).cast<String>(),
    weights: (data['weights'] as List? ?? const []).cast<int>(),
    limit: data['limit'] as int? ?? 0,
    across: 0,
    far: false,
  );

  @override
  List<int> legalMoves(RiverState s) => [
    for (var g = 1; g <= s.everyone; g++)
      if (s.canCross(g)) g,
  ];

  @override
  RiverState? apply(RiverState s, int move) =>
      s.canCross(move) ? s.moved(move) : null;

  @override
  bool isSolved(RiverState s) => s.across == s.everyone;

  @override
  Object encodeMove(int move) => move;

  @override
  int decodeMove(Object? json) => json! as int;

  @override
  Hint<int>? hint(RiverState s, List<int> solution, List<int> history) =>
      searchHint(this, s, (t) => t.across * 2 + (t.far ? 1 : 0));
}
