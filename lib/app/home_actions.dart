import 'package:material_ui/material_ui.dart';

import '../core/daily.dart';
import '../core/game_ui.dart';
import '../ui/kit.dart';
import 'open_level.dart';
import 'scope.dart';

/// The daily puzzle and the way back into an unfinished level.
class HomeActions extends StatelessWidget {
  const HomeActions({super.key, required this.games});
  final List<GameUi<dynamic, dynamic>> games;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) return const SizedBox.shrink();
    final progress = AppScope.of(context).progress;
    final day = dayNumber(DateTime.now());
    final pick = dailyPick(day, games.length);
    final last = progress.resumable;
    final resume = games.where((g) => g.id == last?.game).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkButton(
            label:
                '${progress.dailyDone(day) ? 'Daily solved' : 'Daily puzzle'}'
                '  ·  streak ${progress.streak(day)}',
            fill: progress.dailyDone(day) ? Pz.paperDeep : Pz.ochre,
            onTap: () => openLevel(context, games[pick.game], pick.level),
          ),
          if (last != null && resume != null) ...[
            const SizedBox(height: 8),
            InkButton(
              label: 'Continue ${resume.title} ${last.level}',
              onTap: () => openLevel(context, resume, last.level),
            ),
          ],
        ],
      ),
    );
  }
}
