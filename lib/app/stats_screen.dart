import 'package:material_ui/material_ui.dart';

import '../core/daily.dart';
import '../ui/kit.dart';
import 'page.dart';
import 'scope.dart';

/// "1 h 05 min", or "7 min" under an hour.
String playedText(int ms) {
  final minutes = ms ~/ 60000;
  if (minutes < 60) return '$minutes min';
  return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')} min';
}

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key, required this.games});
  final int games;

  @override
  Widget build(BuildContext context) {
    final p = AppScope.of(context).progress;
    final day = dayNumber(DateTime.now());
    return PaperPage(
      title: 'Stats',
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          for (final (label, value) in [
            ('Levels cleared', '${p.totalSolved} of ${games * levelsPerGame}'),
            ('Stars', '${p.totalStars} of ${games * levelsPerGame * 3}'),
            ('Daily streak', '${p.streak(day)}'),
            ('Best streak', '${p.bestStreak}'),
            ('Time played', playedText(p.playedMs)),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkCard(
                child: Row(
                  children: [
                    Expanded(child: Text(label, style: Pz.title(22))),
                    Text(value, style: Pz.title(24, Pz.inkSoft)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
