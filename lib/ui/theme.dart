import 'package:material_ui/material_ui.dart';

/// Ink-and-paper palette: paper, ink and six gouache colours.
abstract final class Pz {
  static const paper = Color(0xFFF3ECDD);
  static const paperDeep = Color(0xFFE6DBC4);
  static const ink = Color(0xFF2B2622);
  static const inkSoft = Color(0xFF6D6358);
  static const brick = Color(0xFFB5523B);
  static const ochre = Color(0xFFD39B2A);
  static const sage = Color(0xFF6E8B5B);
  static const teal = Color(0xFF2F7F7A);
  static const indigo = Color(0xFF3F5A8A);
  static const plum = Color(0xFF7C4A6E);
  static const six = [brick, ochre, sage, teal, indigo, plum];

  static const display = 'PatrickHand';
  static const body = 'Atkinson';

  static TextStyle title(double size, [Color color = ink]) =>
      TextStyle(fontFamily: display, fontSize: size, height: 1.1, color: color);
  static TextStyle text(double size, [Color color = ink, bool bold = false]) =>
      TextStyle(
        fontFamily: body,
        fontSize: size,
        height: 1.3,
        color: color,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      );
}

ThemeData buildPaperTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: Pz.body,
  scaffoldBackgroundColor: Pz.paper,
  colorScheme: const ColorScheme.light(
    primary: Pz.ink,
    onPrimary: Pz.paper,
    secondary: Pz.teal,
    surface: Pz.paper,
    onSurface: Pz.ink,
  ),
);
