import 'package:material_ui/material_ui.dart';

import '../core/game_ui.dart';
import '../core/progress.dart';
import '../ui/theme.dart';
import 'feedback.dart';
import 'home_screen.dart';
import 'scope.dart';
import 'splash_screen.dart';

class PzzleApp extends StatelessWidget {
  const PzzleApp({
    super.key,
    required this.progress,
    required this.games,
    this.showSplash = true,
    this.silent = false,
  });
  final Progress progress;
  final List<GameUi<dynamic, dynamic>> games;
  final bool showSplash;
  final bool silent;

  @override
  Widget build(BuildContext context) {
    final home = HomeScreen(games: games);
    return AppScope(
      progress: progress,
      feedback: Feedbacker(progress, silent: silent),
      child: MaterialApp(
        title: 'Pzzle',
        debugShowCheckedModeBanner: false,
        theme: buildPaperTheme(),
        builder: (context, child) => ColoredBox(
          color: Pz.ink,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: child,
            ),
          ),
        ),
        home: showSplash ? SplashScreen(next: home) : home,
      ),
    );
  }
}
