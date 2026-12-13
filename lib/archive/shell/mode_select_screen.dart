import 'package:material_ui/material_ui.dart';

import '../core/mode_registry.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({
    super.key,
    required this.modes,
    required this.progress,
    required this.onSelect,
    required this.onSettings,
  });
  final List<ModeEntry> modes;
  final Map<String, int> progress;
  final ValueChanged<ModeEntry> onSelect;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Choose a mode'),
      actions: [
        IconButton(
          onPressed: onSettings,
          icon: const Icon(Icons.tune),
          tooltip: 'Settings',
        ),
      ],
    ),
    body: GridView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: modes.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.22,
      ),
      itemBuilder: (context, index) {
        final mode = modes[index];
        final solved = progress[mode.id] ?? 0;
        return Card(
          child: InkWell(
            onTap: () => onSelect(mode),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    mode.mode == null ? Icons.lock_outline : Icons.grid_4x4,
                    color: mode.accent,
                    size: 25,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mode.mode == null
                            ? 'Coming soon'
                            : '$solved / 30 solved',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xff9a9ba3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
