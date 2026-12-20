import 'package:material_ui/material_ui.dart';

import 'nev_icons.dart';
import 'nev_interaction.dart';
import 'nevkey_theme.dart';

class NevCredentialPalette {
  const NevCredentialPalette(this.top, this.middle, this.bottom);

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

  List<Color> stops(bool vivid) => [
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

  @override
  Widget build(BuildContext context) {
    final options = context.visual;
    final colors = (palette ?? NevCredentialPalette.fromSeed(options.seed))
        .stops(options.vividGradient);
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
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: ink),
          child: child,
        ),
      ),
    );
  }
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
    final fill = selected
        ? const Color(0x29ffffff)
        : NevCredentialSurface.fieldFill;
    final ink = onPressed == null
        ? const Color(0x80ffffff)
        : destructive
        ? const Color(0xffffd8d7)
        : NevCredentialSurface.ink;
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
