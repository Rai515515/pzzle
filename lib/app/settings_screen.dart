import 'package:material_ui/material_ui.dart';

import '../ui/icons.dart';
import '../ui/kit.dart';
import 'page.dart';
import 'scope.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = AppScope.of(context).progress;
    return PaperPage(
      title: 'Settings',
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _Toggle('Sound', progress.sound, progress.setSound),
          _Toggle('Vibration', progress.haptics, progress.setHaptics),
          _Toggle(
            'Reduced motion',
            progress.reducedMotion,
            progress.setReducedMotion,
          ),
          const SizedBox(height: 28),
          InkButton(
            label: 'Reset progress',
            fill: Pz.brick,
            onTap: () => _confirmReset(context),
          ),
          const SizedBox(height: 20),
          Text(
            'Works fully offline. No ads, no accounts, no tracking.\nFonts: Patrick Hand and Atkinson Hyperlegible (OFL).',
            textAlign: TextAlign.center,
            style: Pz.text(13, Pz.inkSoft),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context) {
    final progress = AppScope.of(context).progress;
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0x00000000),
        child: InkCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Erase all stars, streak and stats?',
                textAlign: TextAlign.center,
                style: Pz.title(24),
              ),
              const SizedBox(height: 14),
              InkButton(
                label: 'Keep them',
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 10),
              InkButton(
                label: 'Erase',
                fill: Pz.brick,
                onTap: () {
                  progress.reset();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.label, this.value, this.onChanged);
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    label: label,
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: PressFeedback.wrap(context, () => onChanged(!value)),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkCard(
          child: Row(
            children: [
              Expanded(child: Text(label, style: Pz.title(24))),
              Text(value ? 'On' : 'Off', style: Pz.text(14, Pz.inkSoft)),
              const SizedBox(width: 10),
              CustomPaint(
                painter: InkBoxPainter(
                  fill: value ? Pz.sage : Pz.paper,
                  shadow: false,
                ),
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: value
                      ? const CustomPaint(
                          painter: GlyphPainter(Glyph.check, Pz.paper),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
