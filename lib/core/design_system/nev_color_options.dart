import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'appearance.dart';
import 'nev_icons.dart';
import 'nev_interaction.dart';
import 'nevkey_theme.dart';

String accentName(AppLocalizations strings, AccentColor accent) =>
    switch (accent) {
      AccentColor.blue => strings.blue,
      AccentColor.teal => strings.teal,
      AccentColor.violet => strings.violet,
      AccentColor.ocean => strings.accentOcean,
      AccentColor.indigo => strings.accentIndigo,
      AccentColor.purple => strings.accentPurple,
      AccentColor.lavender => strings.accentLavender,
      AccentColor.emerald => strings.accentEmerald,
      AccentColor.petroleum => strings.accentPetroleum,
      AccentColor.turquoise => strings.accentTurquoise,
      AccentColor.pink => strings.accentPink,
      AccentColor.coral => strings.accentCoral,
      AccentColor.red => strings.accentRed,
      AccentColor.amber => strings.accentAmber,
      AccentColor.sapphire => strings.accentSapphire,
      AccentColor.royal => strings.accentRoyal,
      AccentColor.sky => strings.accentSky,
      AccentColor.denim => strings.accentDenim,
      AccentColor.mint => strings.accentMint,
      AccentColor.jade => strings.accentJade,
      AccentColor.forest => strings.accentForest,
      AccentColor.olive => strings.accentOlive,
      AccentColor.plum => strings.accentPlum,
      AccentColor.amethyst => strings.accentAmethyst,
      AccentColor.orchid => strings.accentOrchid,
      AccentColor.raspberry => strings.accentRaspberry,
      AccentColor.rose => strings.accentRose,
      AccentColor.magenta => strings.accentMagenta,
      AccentColor.ruby => strings.accentRuby,
      AccentColor.garnet => strings.accentGarnet,
      AccentColor.scarlet => strings.accentScarlet,
      AccentColor.tangerine => strings.accentTangerine,
      AccentColor.apricot => strings.accentApricot,
      AccentColor.copper => strings.accentCopper,
      AccentColor.gold => strings.accentGold,
      AccentColor.marigold => strings.accentMarigold,
      AccentColor.sand => strings.accentSand,
      AccentColor.slate => strings.accentSlate,
      AccentColor.graphite => strings.accentGraphite,
      AccentColor.stone => strings.accentStone,
      AccentColor.ink => strings.accentInk,
    };

class NevColorSwatch extends StatelessWidget {
  const NevColorSwatch({
    super.key,
    required this.label,
    required this.colors,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final List<Color> colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: NevPressable(
      selected: selected,
      semanticLabel: label,
      borderRadius: BorderRadius.circular(NevSize.pill),
      onTap: onTap,
      child: SizedBox.square(
        dimension: NevSize.touch,
        child: Padding(
          padding: const EdgeInsets.all(NevSpace.xs),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.first,
              gradient: colors.length == 1
                  ? null
                  : LinearGradient(colors: colors),
              border: Border.all(
                color: selected ? context.solidAccent : context.tokens.line,
                width: selected ? NevSize.focusOutline : NevSize.outline,
              ),
            ),
            child: selected
                ? NevIcon(
                    NevIcons.check,
                    size: NevSize.iconSmall,
                    color: nevAccentInk(colors.first),
                  )
                : null,
          ),
        ),
      ),
    ),
  );
}
