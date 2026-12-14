// QA only (branch qa/smoke): plays every level by touch and records the taps.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/app/app.dart';
import 'package:pzzle/app/board_stage.dart';
import 'package:pzzle/app/play_screen.dart';
import 'package:pzzle/app/play_widgets.dart';
import 'package:pzzle/core/game_ui.dart';
import 'package:pzzle/core/progress.dart';
import 'package:pzzle/games/codebreaker/board.dart';
import 'package:pzzle/games/blockfit/board.dart';
import 'package:pzzle/games/bridges/board.dart';
import 'package:pzzle/games/kakuro/board.dart';
import 'package:pzzle/games/mines/board.dart';
import 'package:pzzle/games/nonogram/board.dart';
import 'package:pzzle/games/sudoku/board.dart';
import 'package:pzzle/games/registry.dart';
import 'package:pzzle/ui/hand.dart';

import '../support/crosscheck_load.dart';
import '../support/shots.dart';

final out = <String, dynamic>{};

void main() {
  setUpAll(loadFonts);
  tearDownAll(() {
    File('qa-paths.json').writeAsStringSync(jsonEncode(out));
  });

  for (final game in allGames) {
    testWidgets(game.id, (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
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
      Future<void> wait([int ms = 400]) async {
        await tester.pump(Duration(milliseconds: ms));
        await tester.pump(const Duration(milliseconds: 100));
      }

      final levels = out[game.id] = <String, dynamic>{};
      for (var level = 0; level <= 5; level++) {
        final rec = levels['$level'] = <String, dynamic>{'g': <dynamic>[]};
        final gestures = rec['g'] as List<dynamic>;
        Future<void> gesture(List<Offset> path) async {
          gestures.add([
            for (final p in path) [p.dx.round(), p.dy.round()],
          ]);
          if (path.length == 1) {
            await tester.tapAt(path.first);
          } else {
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
          }
          await wait();
        }

        try {
          await tester.pumpWidget(const SizedBox.shrink());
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
                        PlayScreen<S, M>(game: ui, pack: pack, level: level),
                  ),
                ),
              );
          await wait(800);
          final stage = find.byWidgetPredicate((w) => w is BoardStage);
          Finder board() => find
              .descendant(of: stage, matching: find.byType(Listener))
              .first;

          if (level == 0) {
            int? step() {
              final hands = find.byType(HandOverlay).evaluate();
              return hands.isEmpty
                  ? null
                  : (hands.first.widget.key! as ValueKey<int>).value;
            }

            for (var i = 0; i < pack.tutorial.steps.length; i++) {
              if (pack.tutorial.steps[i].demo) {
                gestures.add('demo');
                await wait(2400);
                continue;
              }
              final hand = tester.widget<HandOverlay>(find.byType(HandOverlay));
              final origin = tester.getTopLeft(find.byType(HandOverlay));
              final path = [for (final p in hand.path) origin + p];
              if (path.length > 1) await gesture(path);
              if (step() == i) await gesture([path.first]);
              if (step() == i && path.length > 1) await gesture([path.last]);
              if (step() == i) throw StateError('tutorial step $i stuck');
            }
            await wait();
            rec['ok'] = progress.tutorialDone(game.id);
            continue;
          }

          final solution = pack.levels[level - 1].solution;
          rec['moves'] = solution.length;
          rec['par'] = pack.levels[level - 1].par;
          for (var i = 0; i < solution.length; i++) {
            final want = jsonEncode(solution[i]);
            final before = progress.saved(game.id, level)?.moves.length ?? 0;
            bool done() {
              if (find.byType(WinOverlay).evaluate().isNotEmpty) return true;
              final s = progress.saved(game.id, level);
              return s != null &&
                  s.moves.length > before &&
                  jsonEncode(s.moves.last) == want;
            }

            final rect = tester.getRect(board());
            final size = rect.size;
            final dynamic state = (tester.widget(stage) as dynamic).state;
            late final dynamic move;
            late List<Offset> path;
            game.open(<S, M>(GameUi<S, M> ui) {
              final m = ui.engine.decodeMove(solution[i]);
              move = m;
              path = [
                for (final p in ui.handPath(state as S, m, size))
                  rect.topLeft + p,
              ];
            });
            Future<void> at(Offset local) => gesture([rect.topLeft + local]);
            switch (game.id) {
              case 'sudoku':
                final l = SudokuLayout(size, state.size as int);
                await at(l.grid.center(move.cell as int));
                await gesture(path);
              case 'kakuro':
                final l = KakuroLayout(size, state);
                await at(l.grid.center(move.cell as int));
                await gesture(path);
              case 'mines':
                final l = MineLayout(size, state);
                await at((move.action == 1 ? l.flagKey : l.digKey).center);
                await gesture(path);
              case 'nonogram':
                final l = NonoLayout(size, state);
                if (move.value != 0) {
                  await at((move.value == 2 ? l.crossKey : l.fillKey).center);
                }
                await gesture(path);
              case 'codebreaker':
                final l = CodeLayout(size, state);
                for (final c in move as List<int>) {
                  await at(l.keys[c].center);
                }
                await at(l.checkKey.center);
              case 'bridges':
                final g = seaGeom(size, state);
                final a = islandAt(g, state, move.a as int);
                final b = islandAt(g, state, move.b as int);
                await at(a);
                await at(b);
                path = [rect.topLeft + a, rect.topLeft + b];
              case 'blockfit':
                final l = FitLayout(size, state);
                if (move.origin as int >= 0) {
                  for (var t = 0; t <= (move.turn as int); t++) {
                    await at(l.slots[move.piece as int].center);
                  }
                  final cells = state.footprint(
                    move.piece as int,
                    move.origin as int,
                    move.turn as int,
                ) as Iterable;
                  final anchor = cells.cast<int>().reduce(
                    (a, b) => a < b ? a : b,
                  );
                  final spot = l.grid.center(anchor);
                  await at(spot);
                  path = [rect.topLeft + spot];
                } else {
                  await gesture(path);
                }
              case 'pegs' || 'watersort':
                await gesture([path.first]);
                await gesture([path.last]);
              default:
                await gesture(path);
            }
            for (var k = 0; k < 4 && !done(); k++) {
              if (game.id == 'bridges') {
                await gesture([path.first]);
                await gesture([path.last]);
              } else {
                await gesture(path.length > 1 ? path : [path.last]);
              }
            }
            if (!done()) throw StateError('move $i ($want) did not register');
          }
          rec['ok'] = find.byType(WinOverlay).evaluate().isNotEmpty;
          rec['stars'] = progress.stars(game.id, level);
        } catch (e) {
          rec['ok'] = false;
          rec['error'] = '$e';
        }
        tester.takeException();
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
