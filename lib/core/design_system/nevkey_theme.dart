import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'appearance.dart';
import 'nev_brand.dart';

abstract final class NevSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const section = 24.0;
  static const wide = 32.0;
}

abstract final class NevSize {
  static const double entryCurve = 36;
  static const double entryMark = 90;
  static const double carouselInset = 12;
  static const double carouselPeek = .88;
  static const double credentialHeight = 420;
  static const double credentialCompactHeight = 368;
  static const double credentialAssist = 32;
  static const double credentialFirstDepth = .95;
  static const double credentialSecondDepth = .92;
  static const double credentialDepthPeek = 8;
  static const double colorPlane = 144;
  static const double edgeFade = 42;
  static const double serviceSheetFraction = .88;
  static const iconSmall = 16.0;
  static const icon = 20.0;
  static const iconLarge = 24.0;
  static const touch = 48.0;
  static const action = 52.0;
  static const contentMax = 760.0;
  static const dockMax = 352.0;
  static const dockClearance = 84.0;
  static const railAt = 720.0;
  static const railExpandedAt = 1060.0;
  static const dialogMax = 496.0;
  static const alertMax = 368.0;
  static const sheetMax = 560.0;
  static const sheetHandleWidth = 36.0;
  static const dockThreshold = 24.0;
  static const dockReturnThreshold = 8.0;
  static const pill = 100.0;
  static const outline = 1.0;
  static const focusOutline = 2.0;

  static double pageInset(double width) => width >= railAt
      ? NevSpace.wide
      : width < 360
      ? NevSpace.lg
      : NevSpace.xl;
}

abstract final class NevMotion {
  static const brandEntrance = Duration(milliseconds: 420);
  static const feedback = Duration(milliseconds: 110);
  static const themeChange = Duration(milliseconds: 200);
  static const resultNotice = Duration(seconds: 3);
  static const ambientCycle = Duration(seconds: 83);
  static const ambientFrame = Duration(milliseconds: 42);
  static const credentialEntrance = Duration(milliseconds: 420);
  static const credentialLift = _DampedLift();
  static const credentialLiftLag = .027;
  static const backdropColorChange = Duration(milliseconds: 240);
  static const pageOrigin = Offset(.018, .008);
  static const pageForward = Offset(.09, 0);
  static const pageUnder = Offset(-.032, 0);
  static const overlayOrigin = Offset(0, .022);
  static const carouselSpring = (mass: 1.0, stiffness: 285.0, damping: 34.0);
}

class _DampedLift extends Curve {
  const _DampedLift();

  @override
  double transformInternal(double t) {
    // A critically damped arrival with nonzero launch speed.
    double response(double time) =>
        1 - (1 + 3.6 * time) * math.exp(-7.8 * time);
    return response(t) / response(1);
  }
}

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

  double get controlRadius => radius * .68;
  double get modalRadius => radius + NevSpace.xs;
  double get contentGap => spacing + NevSpace.sm;
  double get formSectionGap => spacing;

  List<BoxShadow> elevation(Brightness brightness) => [
    BoxShadow(
      color: Colors.black.withValues(
        alpha: brightness == Brightness.dark ? .30 : .10,
      ),
      blurRadius: NevSpace.xl,
      offset: const Offset(0, NevSpace.xs),
    ),
  ];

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

class NevVisualOptions extends ThemeExtension<NevVisualOptions> {
  const NevVisualOptions({
    this.seed = const Color(0xff2c67c5),
    this.vividGradient = true,
    this.compactCards = false,
    this.reduceGlass = false,
    this.serviceColors = true,
    this.animatedBackdrop = true,
    this.ambientSeed,
  });

  final Color seed;
  final bool vividGradient;
  final bool compactCards;
  final bool reduceGlass;
  final bool serviceColors;
  final bool animatedBackdrop;
  final Color? ambientSeed;

  @override
  NevVisualOptions copyWith({Color? seed}) => NevVisualOptions(
    seed: seed ?? this.seed,
    vividGradient: vividGradient,
    compactCards: compactCards,
    reduceGlass: reduceGlass,
    serviceColors: serviceColors,
    animatedBackdrop: animatedBackdrop,
    ambientSeed: ambientSeed,
  );

  @override
  NevVisualOptions lerp(covariant NevVisualOptions? other, double t) =>
      other == null
      ? this
      : (t < .5 ? this : other).copyWith(seed: Color.lerp(seed, other.seed, t));
}

extension NevKeyThemeContext on BuildContext {
  NevKeyTokens get tokens => Theme.of(this).extension<NevKeyTokens>()!;
  NevVisualOptions get visual =>
      Theme.of(this).extension<NevVisualOptions>() ?? const NevVisualOptions();
  ColorScheme get palette => Theme.of(this).colorScheme;
  Color get solidAccent => visual.seed;
  Color get onSolidAccent => nevAccentInk(solidAccent);
  TextTheme get type => Theme.of(this).textTheme;
  Duration get motion =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : tokens.motion;
}

abstract final class NevKeyTheme {
  static ThemeData build(
    Appearance appearance, {
    required Brightness brightness,
    bool amoled = false,
    NevVisualOptions visual = const NevVisualOptions(),
  }) {
    final dark = brightness == Brightness.dark;
    final style = appearance.style;
    final seed = appearance.customAccent ?? appearance.accent.color;
    final (radius, spacing, millis, curve, blur, strength) = switch (style) {
      VisualStyle.classic => (24.0, 16.0, 225, Curves.easeOutCubic, 9.0, .065),
      VisualStyle.minimal => (15.0, 13.0, 160, Curves.easeOut, 7.0, .035),
      VisualStyle.express => (32.0, 19.0, 275, Curves.easeOutQuart, 11.0, .10),
    };
    final highlight = HSLColor.fromColor(seed)
        .withSaturation(.86)
        .withLightness(.48)
        .toColor();
    final surface = amoled
        ? Colors.black
        : dark
        ? NevBrand.premiumBlack
        : NevBrand.polarWhite;
    final panel = amoled
        ? const Color(0xFF10151E)
        : dark
        ? NevBrand.nightBlue
        : NevBrand.white;
    final line = Color.lerp(
      dark ? const Color(0xFF334050) : NevBrand.blueGray,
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
      panel: panel,
      hero: NevBrand.nightBlue,
      heroEnd: NevBrand.deepBlue,
      glow: highlight.withValues(alpha: strength * (amoled ? .35 : 1)),
      glass: Color.lerp(
        panel,
        highlight,
        dark ? .07 : .025,
      )!.withValues(alpha: style == VisualStyle.minimal ? .96 : .91),
      blur: blur,
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Manrope',
      scaffoldBackgroundColor: surface,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      extensions: [
        tokens,
        visual.copyWith(seed: seed),
      ],
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(tokens.controlRadius),
      borderSide: BorderSide(color: line),
    );
    return theme.copyWith(
      textTheme: theme.textTheme.copyWith(
        headlineLarge: theme.textTheme.headlineLarge?.copyWith(
          fontSize: style == VisualStyle.express ? 40 : 36,
          fontWeight: FontWeight.w800,
          height: 1.09,
          letterSpacing: -1.35,
        ),
        titleLarge: theme.textTheme.titleLarge?.copyWith(
          fontSize: 22,
          height: 1.18,
          fontWeight: FontWeight.w800,
          letterSpacing: -.55,
        ),
        titleMedium: theme.textTheme.titleMedium?.copyWith(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w800,
        ),
        bodyLarge: theme.textTheme.bodyLarge?.copyWith(
          fontSize: 16,
          height: 1.42,
        ),
        bodyMedium: theme.textTheme.bodyMedium?.copyWith(
          fontSize: 14,
          height: 1.42,
        ),
        bodySmall: theme.textTheme.bodySmall?.copyWith(
          fontSize: 12,
          height: 1.42,
        ),
        labelLarge: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(NevSize.touch, NevSize.action),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.controlRadius),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: NevSize.outline),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.panel,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: NevSpace.lg,
          vertical: NevSpace.md,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        disabledBorder: fieldBorder,
        errorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: fieldBorder.copyWith(
          borderSide: BorderSide(
            color: scheme.error,
            width: NevSize.focusOutline,
          ),
        ),
        floatingLabelStyle: TextStyle(color: scheme.onSurfaceVariant),
        focusedBorder: fieldBorder.copyWith(
          borderSide: const BorderSide(width: NevSize.focusOutline)
              .copyWith(color: scheme.primary),
        ),
      ),
      chipTheme: theme.chipTheme.copyWith(
        side: BorderSide(color: line),
        backgroundColor: tokens.panel,
        selectedColor: seed,
        secondarySelectedColor: seed,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : states.contains(WidgetState.selected)
              ? nevAccentInk(seed)
              : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? null
              : states.contains(WidgetState.selected)
              ? seed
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
        indicatorColor: seed,
        selectedIconTheme: IconThemeData(color: nevAccentInk(seed)),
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

Color nevAccentInk(Color fill) =>
    fill.computeLuminance() > .179 ? Colors.black : Colors.white;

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
