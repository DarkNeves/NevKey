import 'package:material_ui/material_ui.dart';

import 'nev_icons.dart';
import 'nev_interaction.dart';
import 'nevkey_theme.dart';

class NevCredentialPalette {
  const NevCredentialPalette(this.top, this.middle, this.bottom)
    : solid = false,
      custom = false,
      text = null,
      detail = null;
  const NevCredentialPalette.solid(Color color)
    : top = color,
      middle = color,
      bottom = color,
      solid = true,
      custom = true,
      text = null,
      detail = null;
  const NevCredentialPalette.customGradient(this.top, this.middle, this.bottom)
    : solid = false,
      custom = true,
      text = null,
      detail = null;
  const NevCredentialPalette._(
    this.top,
    this.middle,
    this.bottom,
    this.solid,
    this.custom,
    this.text,
    this.detail,
  );

  NevCredentialPalette withInks({Color? text, Color? detail}) =>
      text == null && detail == null
      ? this
      : NevCredentialPalette._(
          top,
          middle,
          bottom,
          solid,
          custom,
          text,
          detail,
        );

  factory NevCredentialPalette.fromSeed(Color seed) {
    return NevCredentialPalette(
      Color.lerp(seed, Colors.white, .10)!,
      Color.lerp(seed, const Color(0xff101725), .30)!,
      Color.lerp(seed, const Color(0xff101725), .63)!,
    );
  }

  final Color top;
  final Color middle;
  final Color bottom;
  final bool solid;
  final bool custom;
  final Color? text;
  final Color? detail;

  Color get _automaticInk {
    if (!custom) return NevCredentialSurface.ink;
    return _minimumContrast(Colors.black, [top, middle, bottom]) >
            _minimumContrast(Colors.white, [top, middle, bottom])
        ? Colors.black
        : Colors.white;
  }

  Color get foreground => text ?? _automaticInk;
  Color get supporting =>
      text ?? (custom ? foreground : NevCredentialSurface.mutedInk);
  Color get details => detail ?? foreground;
  Color get rim => foreground.withValues(alpha: .19);
  Color get field => !custom
      ? NevCredentialSurface.fieldFill
      : _automaticInk == Colors.black
      ? const Color(0x19ffffff)
      : const Color(0x19000000);

  bool hasLowTextContrast(bool vivid) {
    final surface = stops(vivid);
    return _minimumContrast(foreground, [
          ...surface,
          for (final stop in surface) Color.alphaBlend(field, stop),
        ]) <
        4.5;
  }

  static double _minimumContrast(Color ink, List<Color> backgrounds) {
    final light = ink.computeLuminance();
    return backgrounds
        .map((background) {
          final base = background.computeLuminance();
          return light > base
              ? (light + .05) / (base + .05)
              : (base + .05) / (light + .05);
        })
        .reduce((a, b) => a < b ? a : b);
  }

  List<Color> stops(bool vivid) => custom
      ? [top, middle, bottom]
      : [
          _backing(vivid ? top : Color.lerp(top, middle, .48)!),
          _backing(middle),
          _backing(vivid ? bottom : Color.lerp(bottom, middle, .48)!),
        ];

  static Color _backing(Color color) {
    while (Color.alphaBlend(
          NevCredentialSurface.fieldFill,
          color,
        ).computeLuminance() >
        .145) {
      color = Color.lerp(color, const Color(0xff0b1423), .16)!;
    }
    return color;
  }
}

class NevCredentialSurface extends StatelessWidget {
  const NevCredentialSurface({super.key, required this.child, this.palette});

  final Widget child;
  final NevCredentialPalette? palette;
  static const ink = Color(0xfffbfcff);
  static const mutedInk = Color(0xffe8efff);
  static const fieldFill = Color(0x12ffffff);

  static NevCredentialPalette? currentOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CredentialTone>()?.palette;

  @override
  Widget build(BuildContext context) {
    final options = context.visual;
    final tones = palette ?? NevCredentialPalette.fromSeed(options.seed);
    final colors = tones.stops(options.vividGradient);
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.tokens.modalRadius),
      child: DecoratedBox(
        position: DecorationPosition.background,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
            stops: const [0, .51, 1],
          ),
        ),
        child: _CredentialTone(
          palette: tones,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.tokens.modalRadius),
              border: Border.all(color: tones.rim, width: NevSize.outline),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: tones.foreground),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _CredentialTone extends InheritedWidget {
  const _CredentialTone({required this.palette, required super.child});
  final NevCredentialPalette palette;

  @override
  bool updateShouldNotify(_CredentialTone oldWidget) =>
      oldWidget.palette != palette;
}

class NevCredentialAction extends StatelessWidget {
  const NevCredentialAction({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.selected = false,
    this.destructive = false,
    this.auxiliary = false,
  });

  final String label;
  final NevIcons icon;
  final VoidCallback? onPressed;
  final bool selected;
  final bool destructive;
  final bool auxiliary;

  @override
  Widget build(BuildContext context) {
    final palette = NevCredentialSurface.currentOf(context);
    final foreground = palette?.details ?? NevCredentialSurface.ink;
    final fill = selected
        ? (palette?.solid == true
              ? foreground.withValues(alpha: .11)
              : const Color(0x29ffffff))
        : palette?.field ?? NevCredentialSurface.fieldFill;
    final ink = onPressed == null
        ? foreground.withValues(alpha: .50)
        : destructive &&
              palette?.custom != true &&
              palette?.detail == null &&
              palette?.text == null
        ? const Color(0xffffd8d7)
        : foreground;
    return Semantics(
      selected: selected ? true : null,
      child: NevIconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, color: fill),
          child: SizedBox.square(
            dimension: auxiliary ? NevSize.credentialAssist : NevSize.touch,
            child: NevIcon(
              icon,
              size: auxiliary ? NevSize.iconSmall : NevSize.icon,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}
