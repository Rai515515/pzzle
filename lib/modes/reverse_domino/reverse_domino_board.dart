import 'package:material_ui/material_ui.dart';

import 'reverse_domino_engine.dart';

class ReverseDominoBoard extends StatelessWidget {
  const ReverseDominoBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final ReverseDominoEngine engine;
  final DominoState state;
  final ValueChanged<Object> onInput;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _inventory('PLAIN', state.plainLeft),
          const SizedBox(width: 18),
          _inventory('SPLIT', state.splitLeft),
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
                  final standing = state.standing[cell];
                  final fallen = state.fallen[cell];
                  final target = engine.pattern[cell];
                  final selected = state.selected == cell;
                  final wall = !engine.isFloor(cell);
                  return Expanded(
                    child: GestureDetector(
                      onTap: wall ? null : () => onInput('cell:$cell'),
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: wall
                              ? const Color(0xff101115)
                              : standing != null
                              ? (selected
                                    ? const Color(0xffda81dc)
                                    : const Color(0xff7974a5))
                              : fallen != null
                              ? const Color(0xffda81dc)
                              : const Color(0xff24262d),
                          borderRadius: BorderRadius.circular(6),
                          border: target != null
                              ? Border.all(
                                  color: const Color(0xff777982),
                                  width: 1.5,
                                )
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            standing != null
                                ? (standing == 'plain' ? '▮' : '✣')
                                : fallen != null
                                ? _arrow(fallen)
                                : target != null
                                ? _arrow(target)
                                : '',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color:
                                  target != null &&
                                      standing == null &&
                                      fallen == null
                                  ? const Color(0xff777982)
                                  : Colors.white,
                            ),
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
        'Tap to place and select · swipe once to push',
        style: TextStyle(color: Color(0xff767881), fontSize: 12),
      ),
    ],
  );

  Widget _inventory(String label, int count) => Column(
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          letterSpacing: 1.2,
          color: Color(0xff858790),
        ),
      ),
      Text(
        '$count',
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
    ],
  );

  String _arrow(String direction) => switch (direction) {
    'up' => '↑',
    'down' => '↓',
    'left' => '←',
    'right' => '→',
    _ => '',
  };
}
