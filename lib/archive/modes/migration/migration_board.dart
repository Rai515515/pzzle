import 'package:material_ui/material_ui.dart';

import 'migration_engine.dart';

class MigrationBoard extends StatelessWidget {
  const MigrationBoard({super.key, required this.engine, required this.state});

  final MigrationEngine engine;
  final MigrationState state;

  @override
  Widget build(BuildContext context) {
    final birds = engine.birdPositions(state).toSet();
    return Column(
      children: [
        Text(
          'FLOCK ${engine.followers + 1}  ·  DELAY ${engine.delay}',
          style: const TextStyle(color: Color(0xff9698a2), letterSpacing: 1.2),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Column(
            children: List.generate(engine.height, (y) {
              return Expanded(
                child: Row(
                  children: List.generate(engine.width, (x) {
                    final cell = y * engine.width + x;
                    final leader = cell == state.leader;
                    final bird = birds.contains(cell);
                    final target = engine.targets.contains(cell);
                    final wall = engine.grid[y][x] == '#';
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: wall
                              ? const Color(0xff101115)
                              : leader
                              ? const Color(0xff79bf82)
                              : bird
                              ? const Color(0xff527f59)
                              : target
                              ? const Color(0xff454c42)
                              : const Color(0xff24262d),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Center(
                          child: Text(
                            leader
                                ? '●'
                                : bird
                                ? '•'
                                : target
                                ? '○'
                                : '',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Swipe to lead the flock · land when every bird reaches a ring',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xff858790), fontSize: 12),
        ),
      ],
    );
  }
}
