import '../../core/engine.dart';

class CodeState {
  const CodeState(
    this.length,
    this.colours,
    this.rows,
    this.repeats,
    this.secret,
    this.given,
    this.guesses,
  );
  final int length;
  final int colours;
  final int rows;
  final bool repeats;
  final List<int> secret;

  /// Old guesses printed on the board at the start.
  final List<List<int>> given;
  final List<List<int>> guesses;

  List<List<int>> get all => [...given, ...guesses];

  /// (right colour and place, right colour wrong place)
  (int, int) score(List<int> guess, [List<int>? against]) {
    final target = against ?? secret;
    var exact = 0;
    for (var i = 0; i < length; i++) {
      if (guess[i] == target[i]) exact++;
    }
    var both = 0;
    for (var c = 0; c < colours; c++) {
      final a = target.where((v) => v == c).length,
          b = guess.where((v) => v == c).length;
      both += a < b ? a : b;
    }
    return (exact, both - exact);
  }
}

/// A move is one full guess.
class CodeEngine extends PuzzleEngine<CodeState, List<int>> {
  const CodeEngine();

  @override
  CodeState load(Map<String, dynamic> data) => CodeState(
    data['length'] as int,
    data['colours'] as int,
    data['rows'] as int,
    data['repeats'] != false,
    (data['secret'] as List).cast<int>().toList(),
    [
      for (final g in (data['history'] as List?) ?? const [])
        (g as List).cast<int>().toList(),
    ],
    const [],
  );

  Iterable<List<int>> codes(CodeState s, [List<int> head = const []]) sync* {
    if (head.length == s.length) {
      yield head;
      return;
    }
    for (var c = 0; c < s.colours; c++) {
      if (s.repeats || !head.contains(c)) yield* codes(s, [...head, c]);
    }
  }

  @override
  List<List<int>> legalMoves(CodeState s) =>
      isSolved(s) || isLost(s) ? const [] : codes(s).toList();

  @override
  CodeState? apply(CodeState s, List<int> m) {
    if (isSolved(s) || isLost(s)) return null;
    if (m.length != s.length || m.any((c) => c < 0 || c >= s.colours))
      return null;
    if (!s.repeats && m.toSet().length != m.length) return null;
    return CodeState(
      s.length,
      s.colours,
      s.rows,
      s.repeats,
      s.secret,
      s.given,
      List.unmodifiable([...s.guesses, List<int>.unmodifiable(m)]),
    );
  }

  @override
  bool isSolved(CodeState s) =>
      s.guesses.isNotEmpty && s.score(s.guesses.last).$1 == s.length;

  @override
  bool isLost(CodeState s) => !isSolved(s) && s.all.length >= s.rows;

  @override
  Object encodeMove(List<int> m) => m;

  @override
  List<int> decodeMove(Object? json) => (json! as List).cast<int>().toList();

  /// The first code that fits every answer seen so far.
  @override
  Hint<List<int>>? hint(
    CodeState s,
    List<List<int>> solution,
    List<List<int>> history,
  ) {
    if (isSolved(s)) return null;
    if (isLost(s)) return const Hint.undo();
    for (final code in codes(s)) {
      if (s.all.every((g) => s.score(g, code) == s.score(g)))
        return Hint.move(code);
    }
    return const Hint.undo();
  }
}
