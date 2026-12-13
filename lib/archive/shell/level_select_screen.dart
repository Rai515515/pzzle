import 'package:material_ui/material_ui.dart';

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({
    super.key,
    required this.title,
    required this.accent,
    required this.pars,
    required this.solved,
    required this.onSelect,
  });
  final String title;
  final Color accent;
  final List<int> pars;
  final Map<int, int> solved;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: GridView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: pars.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final level = index + 1;
        final isSolved = solved.containsKey(level);
        final unlocked = level == 1 || solved.containsKey(level - 1);
        return Material(
          color: unlocked ? const Color(0xff1a1c22) : const Color(0xff141519),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: unlocked ? () => onSelect(level) : null,
            borderRadius: BorderRadius.circular(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$level',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: unlocked ? accent : const Color(0xff54555b),
                  ),
                ),
                const SizedBox(height: 4),
                if (isSolved)
                  Text(
                    '★' *
                        (solved[level]! <= pars[index]
                            ? 3
                            : solved[level]! * 2 <= pars[index] * 3
                            ? 2
                            : 1),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xfff0d365),
                    ),
                  )
                else
                  Icon(
                    unlocked ? Icons.circle_outlined : Icons.lock,
                    size: 13,
                    color: const Color(0xff777982),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
