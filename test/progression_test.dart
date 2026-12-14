import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/app/app.dart';
import 'package:pzzle/app/page.dart';
import 'package:pzzle/app/play_screen.dart';
import 'package:pzzle/core/daily.dart';
import 'package:pzzle/core/game_ui.dart';
import 'package:pzzle/core/progress.dart';
import 'package:pzzle/core/session.dart';
import 'package:pzzle/games/registry.dart';
import 'package:pzzle/ui/grid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/crosscheck_load.dart';

void main() {
  final game = allGames.firstWhere((g) => g.id == 'lightsout');
  final pack = readPack(game.id);
  final level = pack.levels.first;

  test('stars fall with extra moves, mistakes and hints', () {
    int moves(int n, [int hints = 0]) => starsFor(
      kind: GameKind.moves,
      moves: n,
      par: 10,
      hints: hints,
      mistakes: 0,
    );
    expect(moves(10), 3);
    expect(moves(10, 1), 2);
    expect(moves(15), 2);
    expect(moves(16), 1);
    expect(moves(10, 2), 1);
    int logic(int mistakes) => starsFor(
      kind: GameKind.logic,
      moves: 0,
      par: 0,
      hints: 0,
      mistakes: mistakes,
    );
    expect([logic(0), logic(2), logic(3)], [3, 2, 1]);
  });

  test('levels open one at a time, never skipping', () {
    final p = Progress();
    expect(p.unlocked('sudoku', 1), isTrue);
    expect(p.unlocked('sudoku', 2), isFalse);
    p.record('sudoku', 1, 1);
    expect(p.unlocked('sudoku', 2), isTrue);
    expect(p.unlocked('sudoku', 3), isFalse);
    // A daily puzzle can clear a later level without opening the one after.
    p.record('sudoku', 4, 3);
    expect(p.unlocked('sudoku', 4), isTrue);
    expect(p.unlocked('sudoku', 5), isFalse);
  });

  test('each level has three hints of its own', () {
    final p = Progress();
    for (var i = 0; i < 3; i++) {
      expect(p.useHint('sudoku', 1), isTrue);
    }
    expect(p.useHint('sudoku', 1), isFalse);
    expect(p.hintsLeft('sudoku', 2), 3);
    p.record('sudoku', 1, 1);
    expect(p.hintsLeft('sudoku', 1), 3);
  });

  test('the daily puzzle depends only on the date', () {
    final morning = dayNumber(DateTime(2026, 3, 29, 0, 5));
    expect(dayNumber(DateTime(2026, 3, 29, 23, 55)), morning);
    expect(dayNumber(DateTime(2026, 3, 30)), morning + 1);
    expect(dailyPick(morning, 20), dailyPick(morning, 20));
    final cycle = {for (var d = 0; d < 100; d++) dailyPick(morning + d, 20)};
    expect(cycle.length, 100);
    for (final pick in cycle) {
      expect(pick.game, inInclusiveRange(0, 19));
      expect(pick.level, inInclusiveRange(1, 5));
    }
  });

  test('the streak grows on consecutive days and breaks on a gap', () {
    final p = Progress();
    p.completeDaily(100);
    p.completeDaily(100);
    expect(p.streak(100), 1);
    expect(p.streak(101), 1, reason: 'still time to solve today');
    p.completeDaily(101);
    expect(p.streak(101), 2);
    expect(p.streak(103), 0);
    p.completeDaily(103);
    expect(p.streak(103), 1);
    expect(p.bestStreak, 2);
  });

  test('a half-played level survives a restart of the app', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await Progress.load();
    // Typed through open(): an untyped Session cannot hold a game's moves.
    Session<dynamic, dynamic> attempt() => game.open<Session<dynamic, dynamic>>(
      <S, M>(GameUi<S, M> ui) =>
          Session<S, M>(ui.engine, level.data, level.solution),
    );
    final session = attempt();
    expect(
      session.play(session.engine.decodeMove(level.solution.first)),
      isTrue,
    );
    first.saveLevel(game.id, 1, session.encodedHistory, 2);
    first.useHint(game.id, 1);
    first.addPlayed(65000);

    final again = await Progress.load();
    expect(again.resumable, (game: game.id, level: 1));
    final saved = again.saved(game.id, 1)!;
    final restored = attempt()..restore(saved.moves, saved.mistakes);
    expect(restored.encodedHistory, session.encodedHistory);
    expect(restored.mistakes, 2);
    expect(again.hintsLeft(game.id, 1), 2);
    expect(again.playedMs, 65000);

    again.reset();
    final wiped = await Progress.load();
    expect(wiped.resumable, isNull);
    expect(wiped.playedMs, 0);
  });

  test('a level solved out of order does not open the one after it', () {
    final p = Progress()..record('tango', 4, 3);
    expect(p.unlocked('tango', 4), isTrue);
    expect(p.unlocked('tango', 5), isFalse);
  });

  testWidgets('leaving a level and coming back keeps the move', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final progress = Progress()..reducedMotion = true;

    Future<void> openLevelOne() async {
      await tester.pumpWidget(
        PzzleApp(
          progress: progress,
          games: allGames,
          showSplash: false,
          silent: true,
        ),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushReplacement(
            PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => game.open<Widget>(
                <S, M>(GameUi<S, M> ui) =>
                    PlayScreen<S, M>(game: ui, pack: pack, level: 1),
              ),
            ),
          );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
    }

    VoidCallback? undo() => tester
        .widgetList<GlyphButton>(find.byType(GlyphButton))
        .firstWhere((b) => b.label == 'Undo')
        .onTap;

    await openLevelOne();
    expect(undo(), isNull);
    final board = find.byType(Touch);
    final path = game.open<List<Offset>>(<S, M>(GameUi<S, M> ui) {
      final move = ui.engine.decodeMove(level.solution.first);
      return ui.handPath(
        ui.engine.load(level.data),
        move,
        tester.getSize(board),
      );
    });
    await tester.tapAt(tester.getTopLeft(board) + path.first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(progress.saved(game.id, 1)!.moves, hasLength(1));
    await tester.pumpWidget(const SizedBox.shrink());

    await openLevelOne();
    expect(undo(), isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });
}
