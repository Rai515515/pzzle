import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onPlay,
    required this.onTutorial,
    required this.onSettings,
  });
  final VoidCallback onPlay;
  final VoidCallback onTutorial;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              'PZZLE',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(letterSpacing: 6, color: const Color(0xffe8e8ea)),
            ),
            const SizedBox(height: 10),
            const Text(
              'Small puzzles. Clear minds.',
              style: TextStyle(fontSize: 17, color: Color(0xff9a9ba3)),
            ),
            const SizedBox(height: 38),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton(
                onPressed: onPlay,
                child: const Text('Play', style: TextStyle(fontSize: 17)),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: onTutorial,
                icon: const Icon(Icons.school_outlined),
                label: const Text('Tutorials'),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: onSettings,
                icon: const Icon(Icons.tune),
                label: const Text('Settings'),
              ),
            ),
            const Spacer(),
            const Text(
              'OFFLINE BY DESIGN',
              style: TextStyle(
                letterSpacing: 2,
                fontSize: 11,
                color: Color(0xff65666d),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
