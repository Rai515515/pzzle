import 'package:material_ui/material_ui.dart';

import '../core/progress_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});
  final ProgressStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _sound = true;
  bool _haptics = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sound = await widget.store.setting('sound');
    final haptics = await widget.store.setting('haptics');
    if (mounted)
      setState(() {
        _sound = sound;
        _haptics = haptics;
      });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        SwitchListTile(
          title: const Text('Sound'),
          value: _sound,
          onChanged: (value) {
            setState(() => _sound = value);
            widget.store.setSetting('sound', value);
          },
        ),
        SwitchListTile(
          title: const Text('Haptics'),
          value: _haptics,
          onChanged: (value) {
            setState(() => _haptics = value);
            widget.store.setSetting('haptics', value);
          },
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Reset progress?'),
                content: const Text('All solved levels will be cleared.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            );
            if (confirmed == true) await widget.store.reset();
          },
          icon: const Icon(Icons.delete_outline),
          label: const Text('Reset progress'),
        ),
      ],
    ),
  );
}
