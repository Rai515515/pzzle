import 'package:material_ui/material_ui.dart';

import '../core/game_ui.dart';
import '../core/level.dart';
import 'page.dart';
import 'play_screen.dart';
import 'scope.dart';

/// Pushes the play screen of one level of one game.
void pushLevel(
  BuildContext context,
  GameUi<dynamic, dynamic> game,
  GamePack pack,
  int level,
) {
  final page = game.open<Widget>(
    <S, M>(GameUi<S, M> ui) =>
        PlayScreen<S, M>(game: ui, pack: pack, level: level),
  );
  Navigator.push(context, paperRoute<void>(context, page));
}

/// The same, for callers that have not loaded the levels yet.
Future<void> openLevel(
  BuildContext context,
  GameUi<dynamic, dynamic> game,
  int level,
) async {
  final pack = await loadPack(game.id);
  if (context.mounted) pushLevel(context, game, pack, level);
}
