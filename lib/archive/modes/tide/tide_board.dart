import 'package:material_ui/material_ui.dart';

import 'tide_engine.dart';

class TideBoard extends StatelessWidget {
  const TideBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final TideEngine engine;
  final TideState state;
  final ValueChanged<Object> onInput;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.water_drop, color: Color(0xff54c7c0), size: 18),
          const SizedBox(width: 6),
          Text(
            'WATER ${state.water}',
            style: const TextStyle(
              color: Color(0xff54c7c0),
              letterSpacing: 1.2,
            ),
          ),
        ],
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
                  final glyph = engine.grid[y][x];
                  final isPlayer = state.player == cell;
                  final isCrate = state.crates.contains(cell);
                  final color = glyph == '#'
                      ? const Color(0xff101115)
                      : isPlayer
                      ? const Color(0xff54c7c0)
                      : isCrate
                      ? const Color(0xffffa94d)
                      : const Color(0xff24262d);
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          isPlayer
                              ? '●'
                              : isCrate
                              ? '■'
                              : glyph == 'E'
                              ? '◆'
                              : glyph == '#'
                              ? ''
                              : engine.heights[y][x],
                          style: TextStyle(
                            color: isPlayer || isCrate
                                ? const Color(0xff101115)
                                : const Color(0xff7e8089),
                            fontWeight: FontWeight.w800,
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
      const Text(
        'Swipe to move',
        style: TextStyle(color: Color(0xff767881), fontSize: 12),
      ),
    ],
  );
}
