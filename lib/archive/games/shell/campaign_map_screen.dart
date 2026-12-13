import 'package:material_ui/material_ui.dart';

import '../core/campaign_level.dart';
import '../core/game_module.dart';

class CampaignMapScreen extends StatefulWidget {
  const CampaignMapScreen({
    super.key,
    required this.module,
    required this.levels,
    required this.solved,
    required this.onSelect,
    required this.onRefresh,
    required this.onReplayTutorial,
  });

  final GameModule<dynamic> module;
  final List<CampaignLevel> levels;
  final Set<int> solved;
  final Future<void> Function(CampaignLevel) onSelect;
  final Future<Set<int>> Function() onRefresh;
  final VoidCallback onReplayTutorial;

  @override
  State<CampaignMapScreen> createState() => _CampaignMapScreenState();
}

class _CampaignMapScreenState extends State<CampaignMapScreen> {
  late Set<int> _solved = Set.of(widget.solved);

  Future<void> _open(CampaignLevel level) async {
    await widget.onSelect(level);
    final updated = await widget.onRefresh();
    if (mounted) setState(() => _solved = updated);
  }

  @override
  Widget build(BuildContext context) {
    var highestUnlocked = 1;
    while (highestUnlocked < 5 && _solved.contains(highestUnlocked)) {
      highestUnlocked++;
    }
    return Scaffold(
      backgroundColor: const Color(0xff0d1118),
      appBar: AppBar(
        title: Text(widget.module.title),
        backgroundColor: const Color(0xff0d1118),
        actions: [
          TextButton.icon(
            onPressed: widget.onReplayTutorial,
            icon: const Icon(Icons.school_outlined),
            label: const Text('Replay tutorial'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(18),
        itemCount: widget.levels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final level = widget.levels[index];
          final unlocked = level.id <= highestUnlocked;
          final complete = _solved.contains(level.id);
          return Semantics(
            button: unlocked,
            label:
                'Level ${level.id}: ${level.title}, difficulty ${level.difficulty} of 5${complete ? ', complete' : ''}${unlocked ? '' : ', locked'}',
            child: Material(
              color: const Color(0xff171e29),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: unlocked ? () => _open(level) : null,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: widget.module.accent.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Center(
                          child: Text(
                            level.id.toString().padLeft(2, '0'),
                            style: TextStyle(
                              color: widget.module.accent,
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
                            ? widget.module.accent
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
