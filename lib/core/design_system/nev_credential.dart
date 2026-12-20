import 'package:material_ui/material_ui.dart';

import 'nev_icons.dart';
import 'nev_interaction.dart';
import 'nevkey_theme.dart';

class NevCredentialPalette {
  const NevCredentialPalette(this.top, this.middle, this.bottom)
    : solid = false;
  const NevCredentialPalette.solid(Color color)
    : top = color,
      middle = color,
      bottom = color,
      solid = true;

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

  Color get foreground => solid ? nevAccentInk(top) : NevCredentialSurface.ink;
  Color get supporting => solid ? foreground : NevCredentialSurface.mutedInk;
  Color get field => !solid
      ? NevCredentialSurface.fieldFill
      : foreground == Colors.black
      ? const Color(0x19ffffff)
      : const Color(0x19000000);

  List<Color> stops(bool vivid) => solid
      ? [top, top, top]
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
          child: DefaultTextStyle.merge(
            style: TextStyle(color: tones.foreground),
            child: child,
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
    final foreground = palette?.foreground ?? NevCredentialSurface.ink;
    final fill = selected
        ? (palette?.solid == true
              ? foreground.withValues(alpha: .11)
              : const Color(0x29ffffff))
        : palette?.field ?? NevCredentialSurface.fieldFill;
    final ink = onPressed == null
        ? foreground.withValues(alpha: .50)
        : destructive && palette?.solid != true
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
