import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/app/app.dart';
import 'package:pzzle/app/play_screen.dart';
import 'package:pzzle/core/game_ui.dart';
import 'package:pzzle/core/level.dart';
import 'package:pzzle/core/progress.dart';
import 'package:pzzle/games/registry.dart';
import 'package:pzzle/ui/hand.dart';

import 'support/crosscheck_load.dart';
import 'support/shots.dart';

/// Finishes every tutorial with real taps and drags where the hand points.
void main() {
  setUpAll(loadFonts);

  for (final game in allGames) {
    testWidgets('${game.id}: the tutorial can be finished by touch', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final progress = Progress()..reducedMotion = true;
      final pack = readPack(game.id);
      await tester.pumpWidget(
        PzzleApp(
          progress: progress,
          games: allGames,
          showSplash: false,
          silent: true,
        ),
      );
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      navigator.pushReplacement(
        PageRouteBuilder<void>(
          pageBuilder: (_, _, _) => game.open<Widget>(
            <S, M>(GameUi<S, M> ui) =>
                PlayScreen<S, M>(game: ui, pack: pack, level: 0),
          ),
        ),
      );
      Future<void> wait([int ms = 400]) async {
        await tester.pump(Duration(milliseconds: ms));
        await tester.pump(const Duration(milliseconds: 100));
      }

      await wait();
      int? step() {
        final hands = find.byType(HandOverlay).evaluate();
        return hands.isEmpty
            ? null
            : (hands.first.widget.key! as ValueKey<int>).value;
      }

      for (var i = 0; i < pack.tutorial.steps.length; i++) {
        if (pack.tutorial.steps[i].demo) {
          await wait(2400);
          continue;
        }
        expect(step(), i, reason: 'the hand should be on step $i');
        final hand = tester.widget<HandOverlay>(find.byType(HandOverlay));
        final origin = tester.getTopLeft(find.byType(HandOverlay));
        final path = [for (final p in hand.path) origin + p];
        if (path.length > 1) {
          final finger = await tester.startGesture(path.first);
          var from = path.first;
          for (final to in path.skip(1)) {
            for (var k = 1; k <= 8; k++) {
              await finger.moveTo(Offset.lerp(from, to, k / 8)!);
              await tester.pump(const Duration(milliseconds: 16));
            }
            from = to;
          }
          await finger.up();
          await wait();
        }
        // Boards that also accept two taps (or a single tap).
        if (step() == i) {
          await tester.tapAt(path.first);
          await wait();
        }
        if (step() == i && path.length > 1) {
          await tester.tapAt(path.last);
          await wait();
        }
        expect(step(), isNot(i), reason: 'step $i did not respond to touch');
      }
      await wait();
      expect(progress.tutorialDone(game.id), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
}
