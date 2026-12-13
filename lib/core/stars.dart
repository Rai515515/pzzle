enum GameKind { logic, moves }

/// 3 = no hints and at/under par (moves) or no mistakes (logic);
/// 2 = at most one hint and slightly over; 1 = solved.
int starsFor({
  required GameKind kind,
  required int moves,
  required int par,
  required int hints,
  required int mistakes,
}) {
  final clean = kind == GameKind.moves ? moves <= par : mistakes == 0;
  final close = kind == GameKind.moves
      ? moves <= (par * 1.5).ceil()
      : mistakes <= 2;
  if (hints == 0 && clean) return 3;
  if (hints <= 1 && close) return 2;
  return 1;
}
