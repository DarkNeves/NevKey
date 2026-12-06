import 'package:material_ui/material_ui.dart';

import '../../features/settings/appearance_preferences.dart';

@immutable
class NevKeyTokens extends ThemeExtension<NevKeyTokens> {
  const NevKeyTokens({
    required this.radius,
    required this.spacing,
    required this.motion,
    required this.curve,
    required this.line,
    required this.panel,
    required this.hero,
    required this.heroEnd,
    required this.glow,
    required this.glass,
    required this.blur,
  });

  final double radius;
  final double spacing;
  final Duration motion;
  final Curve curve;
  final Color line;
  final Color panel;
  final Color hero;
  final Color heroEnd;
  final Color glow;
  final Color glass;
  final double blur;

  @override
  NevKeyTokens copyWith({
    double? radius,
    double? spacing,
    Duration? motion,
    Curve? curve,
    Color? line,
    Color? panel,
    Color? hero,
    Color? heroEnd,
    Color? glow,
    Color? glass,
    double? blur,
  }) => NevKeyTokens(
    radius: radius ?? this.radius,
    spacing: spacing ?? this.spacing,
    motion: motion ?? this.motion,
    curve: curve ?? this.curve,
    line: line ?? this.line,
    panel: panel ?? this.panel,
    hero: hero ?? this.hero,
    heroEnd: heroEnd ?? this.heroEnd,
    glow: glow ?? this.glow,
    glass: glass ?? this.glass,
    blur: blur ?? this.blur,
  );

  @override
  NevKeyTokens lerp(covariant NevKeyTokens? other, double t) {
    if (other == null) return this;
    return NevKeyTokens(
      radius: radius + (other.radius - radius) * t,
      spacing: spacing + (other.spacing - spacing) * t,
      motion: t < .5 ? motion : other.motion,
      curve: t < .5 ? curve : other.curve,
      line: Color.lerp(line, other.line, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      glow: Color.lerp(glow, other.glow, t)!,
      glass: Color.lerp(glass, other.glass, t)!,
      blur: blur + (other.blur - blur) * t,
    );
  }
}

extension NevKeyThemeContext on BuildContext {
  NevKeyTokens get tokens => Theme.of(this).extension<NevKeyTokens>()!;
  ColorScheme get palette => Theme.of(this).colorScheme;
  TextTheme get type => Theme.of(this).textTheme;
  Duration get motion =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : tokens.motion;
}

abstract final class NevKeyTheme {
  static ThemeData build(
    Appearance appearance, {
    required Brightness brightness,
    bool amoled = false,
  }) {
    final dark = brightness == Brightness.dark;
    final style = appearance.style;
    final seed = appearance.customAccent ?? appearance.accent.color;
    final (radius, spacing, millis, curve, blur, strength) = switch (style) {
      VisualStyle.classic => (24.0, 16.0, 225, Curves.easeOutCubic, 17.0, .13),
      VisualStyle.minimal => (15.0, 13.0, 160, Curves.easeOut, 14.0, .07),
      VisualStyle.express => (32.0, 19.0, 275, Curves.easeOutQuart, 21.0, .21),
    };
    final highlight = HSLColor.fromColor(seed)
        .withSaturation(.86)
        .withLightness(.48)
        .toColor();
    final surface = amoled
        ? Colors.black
        : dark
        ? const Color(0xFF071123)
        : const Color(0xFFF1F6FF);
    final panel = amoled
        ? const Color(0xFF10151E)
        : dark
        ? const Color(0xFF151E2D)
        : const Color(0xFFFDFEFF);
    final line = Color.lerp(
      dark ? const Color(0xFF334050) : const Color(0xFFD8E1ED),
      seed,
      .035,
    )!;
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness)
        .copyWith(
          primary: _accessibleAccent(seed, dark),
          onPrimary: dark ? const Color(0xFF081531) : Colors.white,
          primaryContainer: Color.lerp(panel, highlight, dark ? .21 : .12)!,
          onPrimaryContainer: dark
              ? const Color(0xFFE3EEFF)
              : const Color(0xFF143B75),
          onSurface: dark ? const Color(0xFFEDF4FF) : const Color(0xFF101E39),
          onSurfaceVariant: dark
              ? const Color(0xFFB1C4E3)
              : const Color(0xFF425A80),
          surface: surface,
          surfaceContainerLow: panel,
          outlineVariant: line,
        );
    final tokens = NevKeyTokens(
      radius: radius,
      spacing: spacing,
      motion: Duration(milliseconds: millis),
      curve: curve,
      line: line,
      panel: Color.lerp(panel, highlight, dark ? .035 : .012)!,
      hero: Color.lerp(const Color(0xFF081B4B), highlight, .36)!,
      heroEnd: Color.lerp(highlight, const Color(0xFF214BFF), .24)!,
      glow: highlight.withValues(alpha: strength * (dark ? 2.8 : 1.6)),
      glass: Color.lerp(
        panel,
        highlight,
        dark ? .07 : .025,
      )!.withValues(alpha: style == VisualStyle.minimal ? .91 : .83),
      blur: blur,
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: surface,
      extensions: [tokens],
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius * .74),
      borderSide: BorderSide(color: line),
    );
    return theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        headlineLarge: theme.textTheme.headlineLarge?.copyWith(
          fontSize: style == VisualStyle.express ? 40 : 36,
          fontWeight: FontWeight.w800,
          height: 1.09,
          letterSpacing: -1.65,
        ),
        titleLarge: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -.55,
        ),
        titleMedium: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        labelLarge: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius * .72),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.panel,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      chipTheme: theme.chipTheme.copyWith(
        side: BorderSide(color: line),
        backgroundColor: tokens.panel,
        selectedColor: scheme.primaryContainer,
        secondarySelectedColor: scheme.primaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : states.contains(WidgetState.selected)
              ? scheme.primary
              : tokens.panel,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? Colors.transparent : line,
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        useIndicator: true,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.primary),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.panel,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
        ),
      ),
    );
  }
}

Color _accessibleAccent(Color seed, bool dark) {
  final target = dark ? Colors.white : Colors.black;
  final background = dark ? const Color(0xFF081531) : Colors.white;
  var value = seed;
  for (var step = 0; step < 14; step++) {
    final a = value.computeLuminance();
    final b = background.computeLuminance();
    final contrast = (a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05));
    if (contrast >= 4.8) return value;
    value = Color.lerp(value, target, .12)!;
  }
  return value;
}
