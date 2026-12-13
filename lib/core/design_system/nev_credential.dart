import 'package:material_ui/material_ui.dart';

import 'nev_icons.dart';
import 'nev_interaction.dart';
import 'nevkey_theme.dart';

class NevCredentialSurface extends StatelessWidget {
  const NevCredentialSurface({super.key, required this.child});

  final Widget child;
  static const ink = Color(0xfffbfcff);
  static const mutedInk = Color(0xffe8efff);
  static const fieldFill = Color(0x12ffffff);

  static Color _backing(Color color) {
    while (Color.alphaBlend(fieldFill, color).computeLuminance() > .161) {
      color = Color.lerp(color, const Color(0xff0b1423), .16)!;
    }
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final options = context.visual;
    final seed = options.seed;
    final top = _backing(
      Color.lerp(seed, Colors.white, options.vividGradient ? .10 : .025)!,
    );
    final bottom = _backing(
      Color.lerp(
        seed,
        const Color(0xff0b1423),
        options.vividGradient ? .65 : .36,
      )!,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.tokens.modalRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [top, bottom],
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
  });

  final String label;
  final NevIcons icon;
  final VoidCallback? onPressed;
  final bool selected;
  final bool destructive;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected ? true : null,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected
            ? const Color(0x29ffffff)
            : NevCredentialSurface.fieldFill,
      ),
      child: NevIconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: NevIcon(
          icon,
          size: NevSize.icon,
          color: onPressed == null
              ? const Color(0x80ffffff)
              : destructive
              ? const Color(0xffffd8d7)
              : NevCredentialSurface.ink,
        ),
      ),
    ),
  );
}
