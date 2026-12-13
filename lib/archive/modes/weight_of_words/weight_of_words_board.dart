import 'package:material_ui/material_ui.dart';

import 'weight_of_words_engine.dart';

class WeightOfWordsBoard extends StatelessWidget {
  const WeightOfWordsBoard({
    super.key,
    required this.engine,
    required this.state,
    required this.onInput,
  });
  final WeightOfWordsEngine engine;
  final WeightState state;
  final ValueChanged<Object> onInput;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Wrap(
        spacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < engine.targets.length; i++)
            ChoiceChip(
              label: Text(
                'SCALE ${i + 1} · ${engine.targets[i]} · ${state.pans[i].map((t) => t.letter).join()}',
              ),
              selected: state.activeScale == i,
              onSelected: (_) => onInput('scale:$i'),
            ),
        ],
      ),
      const SizedBox(height: 14),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xff24262d),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              'PAN ${state.activeScale + 1}',
              style: const TextStyle(color: Color(0xfff0d365), fontSize: 12),
            ),
            const SizedBox(height: 7),
            Text(
              state.pans[state.activeScale].map((tile) => tile.letter).join(),
              style: const TextStyle(
                fontSize: 26,
                letterSpacing: 4,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'mass ${engine.mass(state.pans[state.activeScale].map((t) => t.letter).join())}',
              style: const TextStyle(color: Color(0xff858790), fontSize: 12),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        alignment: WrapAlignment.center,
        children: [
          for (final tile in state.tray)
            ActionChip(
              label: Text(tile.letter),
              onPressed: () => onInput('letter:${tile.index}'),
            ),
        ],
      ),
      const Spacer(),
      Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => onInput('remove'),
              icon: const Icon(Icons.backspace_outlined),
              label: const Text('Remove last'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => onInput('submit'),
              icon: const Icon(Icons.balance),
              label: const Text('Submit'),
            ),
          ),
        ],
      ),
    ],
  );
}
