import 'package:material_ui/material_ui.dart';

import '../core/game_module.dart';

class CampaignCollectionScreen extends StatelessWidget {
  const CampaignCollectionScreen({
    super.key,
    required this.modules,
    required this.progress,
    required this.onOpen,
  });

  final List<GameModule<dynamic>> modules;
  final Map<String, Set<int>> progress;
  final ValueChanged<GameModule<dynamic>> onOpen;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff0d1118),
    body: SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _header(context)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
            sliver: SliverGrid.builder(
              itemCount: modules.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 340,
                mainAxisExtent: 188,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) => _GameCard(
                module: modules[index],
                solved: progress[modules[index].id]?.length ?? 0,
                onTap: () => onOpen(modules[index]),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PZZLE / COLLECTION',
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: const Color(0xff98a6b8), letterSpacing: 2.2),
        ),
        const SizedBox(height: 10),
        Text(
          'Small worlds.\nBig ideas.',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: const Color(0xfff4f2ec),
            height: 1.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${modules.length} playable games · five hand-authored puzzles each',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: const Color(0xffaab2bf)),
        ),
      ],
    ),
  );
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.module,
    required this.solved,
    required this.onTap,
  });
  final GameModule<dynamic> module;
  final int solved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${module.title}. $solved of 5 solved. ${module.mechanicSummary}',
    child: Material(
      color: const Color(0xff171e29),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: module.accent, width: 3)),
            gradient: LinearGradient(
              colors: [
                module.accent.withValues(alpha: .16),
                const Color(0xff171e29),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(module.icon, color: module.accent, size: 24),
                    const Spacer(),
                    Text(
                      '$solved / 5',
                      style: TextStyle(
                        color: module.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  module.title,
                  style: const TextStyle(
                    color: Color(0xfff4f2ec),
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  module.tagline,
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
        ),
      ),
    ),
  );
}
