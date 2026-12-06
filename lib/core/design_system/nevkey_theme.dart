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
  });

  final double radius;
  final double spacing;
  final Duration motion;
  final Curve curve;
  final Color line;
  final Color panel;
  final Color hero;
  final Color heroEnd;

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
  }) => NevKeyTokens(
    radius: radius ?? this.radius,
    spacing: spacing ?? this.spacing,
    motion: motion ?? this.motion,
    curve: curve ?? this.curve,
    line: line ?? this.line,
    panel: panel ?? this.panel,
    hero: hero ?? this.hero,
    heroEnd: heroEnd ?? this.heroEnd,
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
    final seed = appearance.accent.color;
    final (radius, spacing, millis, curve) = switch (style) {
      VisualStyle.classic => (24.0, 16.0, 220, Curves.easeOutCubic),
      VisualStyle.minimal => (13.0, 12.0, 160, Curves.easeOut),
      VisualStyle.express => (32.0, 20.0, 320, Curves.easeOutQuart),
    };
    final surface = amoled
        ? Colors.black
        : dark
        ? const Color(0xFF101722)
        : const Color(0xFFF5F7FB);
    final panel = amoled
        ? const Color(0xFF141922)
        : dark
        ? const Color(0xFF1A2433)
        : Colors.white;
    final line = dark ? const Color(0xFF354153) : const Color(0xFFDAE2EE);
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness)
        .copyWith(
          primary: dark ? Color.lerp(seed, Colors.white, .55)! : seed,
          onPrimary: dark ? const Color(0xFF0B1422) : Colors.white,
          surface: surface,
          surfaceContainerLow: panel,
          outlineVariant: line,
        );
    final tint = switch (style) {
      VisualStyle.classic => .08,
      VisualStyle.minimal => .0,
      VisualStyle.express => .24,
    };
    final tokens = NevKeyTokens(
      radius: radius,
      spacing: spacing,
      motion: Duration(milliseconds: millis),
      curve: curve,
      line: line,
      panel: Color.lerp(panel, scheme.primaryContainer, tint)!,
      hero: Color.lerp(seed, const Color(0xFF081529), dark ? .56 : .39)!,
      heroEnd: Color.lerp(
        seed,
        const Color(0xFF081529),
        style == VisualStyle.express ? .08 : .23,
      )!,
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: surface,
      extensions: [tokens],
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius * .72),
      borderSide: BorderSide(color: line),
    );
    return theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        headlineLarge: theme.textTheme.headlineLarge?.copyWith(
          fontSize: style == VisualStyle.express ? 38 : 34,
          fontWeight: FontWeight.w800,
          height: 1.14,
          letterSpacing: -1.4,
        ),
        titleLarge: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -.45,
        ),
        titleMedium: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
        labelLarge: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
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
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.panel,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        height: 69,
        labelTextStyle: WidgetStatePropertyAll(
          theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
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
