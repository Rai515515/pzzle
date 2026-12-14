/// The daily puzzle and its streak, both pure functions of the calendar date.
library;

const levelsPerGame = 5;

/// Whole days since 1970 for the local calendar date of [now].
int dayNumber(DateTime now) =>
    DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Same date, same puzzle. The step of 37 shares no factor with the level count, so with
/// the current game count every level comes up once before any repeats.
({int game, int level}) dailyPick(int day, int games) {
  final k = (day * 37 + 11) % (games * levelsPerGame);
  return (game: k ~/ levelsPerGame, level: k % levelsPerGame + 1);
}
