import 'package:material_ui/material_ui.dart';

import 'puzzle_mode.dart';

class ModeEntry {
  const ModeEntry({
    required this.id,
    required this.title,
    required this.accent,
    required this.mode,
  });

  final String id;
  final String title;
  final Color accent;
  final PuzzleMode? mode;
}

class ModeRegistry {
  static const _colors = [
    Color(0xff54c7c0),
    Color(0xffa487ff),
    Color(0xffffa94d),
    Color(0xffef7189),
    Color(0xfff0d365),
    Color(0xff79bf82),
    Color(0xff65a7ec),
    Color(0xffda81dc),
  ];
  static const _names = [
    ('tide', 'Tide'),
    ('echo_steps', 'Echo Steps'),
    ('crease', 'Crease'),
    ('inkblot', 'Inkblot'),
    ('weight_of_words', 'Weight of Words'),
    ('migration', 'Migration'),
    ('lag', 'Lag'),
    ('reverse_domino', 'Reverse Domino'),
  ];

  static List<ModeEntry> entries([List<PuzzleMode> modes = const []]) {
    final available = {for (final mode in modes) mode.id: mode};
    return List.generate(_names.length, (index) {
      final (id, title) = _names[index];
      return ModeEntry(
        id: id,
        title: title,
        accent: _colors[index],
        mode: available[id],
      );
    });
  }
}
