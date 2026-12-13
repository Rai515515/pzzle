import 'package:material_ui/material_ui.dart';

import 'echo_steps_engine.dart';

class EchoStepsBoard extends StatelessWidget {
  const EchoStepsBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final EchoStepsEngine engine;
  final EchoState state;
  final ValueChanged<Object> onInput;

  @override
  Widget build(BuildContext context) {
    final ghosts = engine.ghostPositions(state, state.tick);
    return Column(
      children: [
        Text(
          'RUN ${state.run}/${engine.runs}  ·  STEP ${state.tick}/${engine.budget}',
          style: const TextStyle(color: Color(0xff9698a2), letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Column(
            children: List.generate(
              engine.height,
              (y) => Expanded(
                child: Row(
                  children: List.generate(engine.width, (x) {
                    final cell = y * engine.width + x;
                    final tile = engine.grid[y][x];
                    final player = cell == state.player;
                    final ghostCount = ghosts.where((g) => g == cell).length;
                    final isWall = tile == '#';
                    final color = isWall
                        ? const Color(0xff101115)
                        : player
                        ? const Color(0xffa487ff)
                        : ghostCount > 0
                        ? const Color(0xff68599a)
                        : const Color(0xff24262d);
                    final label = player
                        ? '●'
                        : ghostCount > 0
                        ? '◌'
                        : switch (tile) {
                            'E' => '◆',
                            'a' || 'b' || 'c' => tile,
                            'A' || 'B' || 'C' => tile,
                            _ => '',
                          };
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Center(
                          child: Text(
                            label,
                            style: TextStyle(
                              color: tile == 'E'
                                  ? const Color(0xfff0d365)
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${state.ghostPaths.length} echo${state.ghostPaths.length == 1 ? '' : 'es'} replaying',
          style: const TextStyle(color: Color(0xff767881), fontSize: 12),
        ),
      ],
    );
  }
}
