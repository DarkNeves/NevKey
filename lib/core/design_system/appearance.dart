import 'package:material_ui/material_ui.dart';

enum AppearanceTheme { system, light, dark, amoled }

enum VisualStyle { classic, minimal, express }

enum AccentColor {
  blue(Color(0xFF2C67C5)),
  teal(Color(0xFF087B74)),
  violet(Color(0xFF6F4BC6)),
  ocean(Color(0xFF3987D4)),
  indigo(Color(0xFF5965D8)),
  purple(Color(0xFF9565D6)),
  lavender(Color(0xFFA187D9)),
  emerald(Color(0xFF319B75)),
  petroleum(Color(0xFF279C9B)),
  turquoise(Color(0xFF36A9BC)),
  pink(Color(0xFFCF709D)),
  coral(Color(0xFFD77D70)),
  red(Color(0xFFC95059)),
  amber(Color(0xFFCF9A43));

  const AccentColor(this.color);
  final Color color;
}

typedef Appearance = ({
  AppearanceTheme theme,
  VisualStyle style,
  AccentColor accent,
  Color? customAccent,
  bool haptics,
});
