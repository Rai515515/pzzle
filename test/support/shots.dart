import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/app/app.dart';
import 'package:pzzle/app/play_screen.dart';
import 'package:pzzle/core/game_ui.dart';
import 'package:pzzle/core/level.dart';
import 'package:pzzle/core/progress.dart';

import 'crosscheck_load.dart';

Future<void> loadFonts() async {
  const fonts = {
    'PatrickHand': ['PatrickHand-Regular.ttf'],
    'Atkinson': [
      'AtkinsonHyperlegible-Regular.ttf',
      'AtkinsonHyperlegible-Bold.ttf',
    ],
  };
  for (final entry in fonts.entries) {
    final loader = FontLoader(entry.key);
    for (final file in entry.value) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(File('assets/fonts/$file').readAsBytesSync()),
        ),
      );
    }
    await loader.load();
  }
}

/// Renders [page] on a phone-sized surface and writes it to [path].
Future<void> snap(
  WidgetTester tester,
  Widget page,
  String path, {
  Progress? progress,
  List<GameUi<dynamic, dynamic>> games = const [],
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final state = progress ?? (Progress()..reducedMotion = true);
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: PzzleApp(
        progress: state,
        games: games,
        showSplash: false,
        silent: true,
      ),
    ),
  );
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  navigator.pushReplacement(
    PageRouteBuilder<void>(pageBuilder: (_, _, _) => page),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 30)),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  // Unmount so tutorial timers and animations are cancelled.
  await tester.pumpWidget(const SizedBox.shrink());
}

/// Screenshots of the tutorial and all five levels of one game.
void gameShots<S, M>(GameUi<S, M> game) {
  setUpAll(loadFonts);
  final GamePack pack = readPack(game.id);
  for (var level = 0; level <= 5; level++) {
    testWidgets('${game.id} screenshot $level', (tester) async {
      await snap(
        tester,
        PlayScreen<S, M>(game: game, pack: pack, level: level),
        'docs/screens/${game.id}/${level == 0 ? 'tutorial' : 'level$level'}.png',
      );
    });
  }
}
