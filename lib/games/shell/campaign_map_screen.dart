import 'package:flutter/material.dart';

import '../core/campaign_level.dart';
import '../core/game_module.dart';

class CampaignMapScreen extends StatelessWidget {
  const CampaignMapScreen({
    super.key,
    required this.module,
    required this.levels,
    required this.solved,
    required this.onSelect,
  });

  final GameModule<dynamic> module;
  final List<CampaignLevel> levels;
  final Set<int> solved;
  final ValueChanged<CampaignLevel> onSelect;

  @override
  Widget build(BuildContext context) {
    var highestUnlocked = 1;
    while (highestUnlocked < 5 && solved.contains(highestUnlocked)) {
      highestUnlocked++;
    }
    return Scaffold(
      backgroundColor: const Color(0xff0d1118),
      appBar: AppBar(
        title: Text(module.title),
        backgroundColor: const Color(0xff0d1118),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: levels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final level = levels[index];
          final unlocked = level.id <= highestUnlocked;
          final complete = solved.contains(level.id);
          return Semantics(
            button: unlocked,
            label:
                'Level ${level.id}: ${level.title}, difficulty ${level.difficulty} of 5${complete ? ', complete' : ''}${unlocked ? '' : ', locked'}',
            child: Material(
              color: const Color(0xff171e29),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: unlocked ? () => onSelect(level) : null,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: module.accent.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Center(
                          child: Text(
                            level.id.toString().padLeft(2, '0'),
                            style: TextStyle(
                              color: module.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              level.title,
                              style: const TextStyle(
                                color: Color(0xfff4f2ec),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              level.objective,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xffaab2bf),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        complete
                            ? Icons.check_circle
                            : unlocked
                            ? Icons.arrow_forward_ios
                            : Icons.lock_outline,
                        size: 18,
                        color: complete
                            ? module.accent
                            : const Color(0xff8290a1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
