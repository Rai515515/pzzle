import 'package:material_ui/material_ui.dart';

import 'lag_engine.dart';

class LagBoard extends StatelessWidget {
  const LagBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final LagEngine engine;
  final LagState state;
  final ValueChanged<Object> onInput;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'INPUT QUEUE',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              color: Color(0xff858790),
            ),
          ),
          const SizedBox(width: 12),
          for (final item in state.pending)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Chip(
                label: Text(_arrow(item)),
                visualDensity: VisualDensity.compact,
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
                  final player = cell == state.player;
                  final guard = engine.guardPositions(state).contains(cell);
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: glyph == '#'
                            ? const Color(0xff101115)
                            : player
                            ? const Color(0xff65a7ec)
                            : guard
                            ? const Color(0xffef7189)
                            : const Color(0xff24262d),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Center(
                        child: Text(
                          player
                              ? '●'
                              : guard
                              ? 'g'
                              : glyph == 'E'
                              ? '◆'
                              : glyph == '^'
                              ? (state.turn.isEven ? '▲' : '▽')
                              : '',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: glyph == '^'
                                ? const Color(0xffffa94d)
                                : Colors.white,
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
        'Swipe or wait · moves take two turns to arrive',
        style: TextStyle(color: Color(0xff767881), fontSize: 12),
      ),
    ],
  );

  String _arrow(String direction) => switch (direction) {
    'up' => '↑',
    'down' => '↓',
    'left' => '←',
    'right' => '→',
    'wait' => '·',
    _ => '·',
  };
}
