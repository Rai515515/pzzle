import 'package:material_ui/material_ui.dart';

import 'crease_engine.dart';

class CreaseBoard extends StatelessWidget {
  const CreaseBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final CreaseEngine engine;
  final CreaseState state;
  final ValueChanged<Object> onInput;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        'FOLDS ${state.folds} / ${engine.maxFolds}',
        style: const TextStyle(color: Color(0xff9698a2), letterSpacing: 1.2),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: Column(
          children: List.generate(
            state.height,
            (y) => Expanded(
              child: Row(
                children: List.generate(state.width, (x) {
                  final stack = state.cells[y * state.width + x];
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xff24262d),
                        border: Border.all(color: const Color(0xff4b4e58)),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Center(
                        child: Text(
                          stack.join('\n'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xfff0d365),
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
      const SizedBox(height: 10),
      Wrap(
        spacing: 5,
        runSpacing: 4,
        alignment: WrapAlignment.center,
        children: [
          for (var line = 1; line < state.width; line++) ...[
            _foldButton('← $line', 'v', 'left', line),
            _foldButton('$line →', 'v', 'right', line),
          ],
          for (var line = 1; line < state.height; line++) ...[
            _foldButton('↑ $line', 'h', 'up', line),
            _foldButton('$line ↓', 'h', 'down', line),
          ],
        ],
      ),
    ],
  );

  Widget _foldButton(String label, String axis, String side, int line) =>
      OutlinedButton(
        onPressed: () => onInput('fold:$axis:$side:$line'),
        style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
        child: Text(label, style: const TextStyle(fontSize: 11)),
      );
}
