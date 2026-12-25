import 'package:material_ui/material_ui.dart';

import 'nev_brand.dart';

enum AppearanceTheme { system, light, dark, amoled }

enum VisualStyle { classic, minimal, express }

enum AccentColor {
  blue(NevBrand.blue),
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
  amber(Color(0xFFCF9A43)),
  sapphire(Color(0xFF195EEF)),
  royal(Color(0xFF2E409B)),
  sky(Color(0xFF1787AD)),
  denim(Color(0xFF37639D)),
  mint(Color(0xFF23A78B)),
  jade(Color(0xFF23785D)),
  forest(Color(0xFF486E30)),
  olive(Color(0xFF758633)),
  plum(Color(0xFF853B91)),
  amethyst(Color(0xFF8A56BC)),
  orchid(Color(0xFFAC66CA)),
  raspberry(Color(0xFFA73575)),
  rose(Color(0xFFBB4E80)),
  magenta(Color(0xFFC43B8C)),
  ruby(Color(0xFFAA304F)),
  garnet(Color(0xFF873447)),
  scarlet(Color(0xFFC24241)),
  tangerine(Color(0xFFE16E27)),
  apricot(Color(0xFFD3824A)),
  copper(Color(0xFF9E5331)),
  gold(Color(0xFFA57C17)),
  marigold(Color(0xFFD2A422)),
  sand(Color(0xFFB59B60)),
  slate(Color(0xFF50627B)),
  graphite(Color(0xFF5C626D)),
  stone(Color(0xFF7F7870)),
  ink(Color(0xFF25364E));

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
