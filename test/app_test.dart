import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/app/app.dart';
import 'package:pzzle/core/progress.dart';
import 'package:pzzle/games/registry.dart';
import 'package:pzzle/ui/hand.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/crosscheck_load.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 150));
    }
  }

  Future<void> open(WidgetTester tester, Progress progress) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    // A load cached by an earlier test belongs to its fake clock and never completes.
    rootBundle.clear();
    await tester.pumpWidget(
      PzzleApp(
        progress: progress,
        games: allGames,
        showSplash: false,
        silent: true,
      ),
    );
    await settle(tester);
  }

  test('there are twenty distinct games', () {
    expect(allGames.length, 20);
    expect({for (final g in allGames) g.id}.length, 20);
    for (final g in allGames) {
      expect(readPack(g.id).levels.length, 5, reason: g.id);
    }
  });

  test('levels unlock in order and progress survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await Progress.load();
    expect(first.unlocked('sudoku', 1), isFalse);
    first.finishTutorial('sudoku');
    expect(first.unlocked('sudoku', 1), isTrue);
    expect(first.unlocked('sudoku', 2), isFalse);
    expect(
      first.record('sudoku', 1, 3),
      isTrue,
      reason: 'first 3 stars gives a hint',
    );
    expect(first.record('sudoku', 1, 3), isFalse);
    final again = await Progress.load();
    expect(again.unlocked('sudoku', 2), isTrue);
    expect(again.stars('sudoku', 1), 3);
    expect(again.hints, Progress.startingHints + 1);
    again.reset();
    expect((await Progress.load()).totalStars, 0);
  });

  testWidgets('home to level map: levels locked until the tutorial', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await open(tester, Progress()..reducedMotion = true);
    expect(find.text(allGames.first.title), findsOneWidget);
    await tester.tap(find.text(allGames.first.title));
    await settle(tester);
    expect(find.text('Start the tutorial'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Level 1, .*, locked')),
      findsOneWidget,
    );
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('finishing a tutorial opens level 1', (tester) async {
    final progress = Progress()..reducedMotion = true;
    await open(tester, progress);
    final game = allGames.firstWhere((g) => g.id == 'lightsout');
    final pack = readPack(game.id);
    await tester.scrollUntilVisible(find.text(game.title), 200);
    await tester.ensureVisible(find.text(game.title));
    await settle(tester);
    await tester.tap(find.text(game.title));
    await settle(tester);
    await tester.tap(find.text('Start the tutorial'));
    await settle(tester);
    // Demo steps play themselves; the others are tapped where the hand points.
    for (final step in pack.tutorial.steps) {
      if (step.demo) {
        await tester.pump(const Duration(milliseconds: 2400));
      } else {
        final hand = tester.widget<HandOverlay>(find.byType(HandOverlay));
        final origin = tester.getTopLeft(find.byType(HandOverlay));
        await tester.tapAt(origin + hand.path.first);
      }
      await settle(tester);
    }
    expect(progress.tutorialDone(game.id), isTrue);
    expect(progress.unlocked(game.id, 1), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('every game opens from the grid without errors', (tester) async {
    await open(tester, Progress()..reducedMotion = true);
    for (final game in allGames) {
      await tester.scrollUntilVisible(find.text(game.title), 150);
      await tester.ensureVisible(find.text(game.title));
      await settle(tester);
      await tester.tap(find.text(game.title));
      await settle(tester);
      expect(tester.takeException(), isNull, reason: game.id);
      expect(find.text('Start the tutorial'), findsOneWidget, reason: game.id);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await settle(tester);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
