import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/progress.dart';
import 'games/registry.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(PzzleApp(progress: await Progress.load(), games: allGames));
}
