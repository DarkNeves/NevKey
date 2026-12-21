import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'appearance.dart';
import 'nev_icons.dart';
import 'nev_controls.dart';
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

class NevColorGrid extends StatelessWidget {
  const NevColorGrid({super.key, required this.swatches});

  final List<NevColorSwatch> swatches;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (swatches.isEmpty) return const SizedBox.shrink();
      final columns = (constraints.maxWidth / NevSize.touch).floor().clamp(
        1,
        8,
      );
      final rows = (swatches.length / columns).ceil();
      return Column(
        children: [
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (
                  var i = row * swatches.length ~/ rows;
                  i < (row + 1) * swatches.length ~/ rows;
                  i++
                )
                  Expanded(child: Center(child: swatches[i])),
              ],
            ),
        ],
      );
    },
  );
}

class NevColorEditor extends StatefulWidget {
  const NevColorEditor({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final Color value;
  final ValueChanged<Color> onChanged;

  @override
  State<NevColorEditor> createState() => _NevColorEditorState();
}

class _NevColorEditorState extends State<NevColorEditor> {
  late HSLColor _hsl = HSLColor.fromColor(widget.value);
  late final _hex = TextEditingController(text: _format(widget.value));
  bool _invalid = false;

  static String _format(Color value) =>
      '#${(value.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  void _slide(HSLColor next) {
    final value = next.toColor();
    setState(() {
      _hsl = next;
      _invalid = false;
      _hex.text = _format(value);
    });
    widget.onChanged(value);
  }

  void _type(String source) {
    final text = source.trim().replaceFirst(RegExp(r'^#'), '');
    final valid = RegExp(r'^[a-fA-F0-9]{6}$').hasMatch(text);
    setState(() => _invalid = !valid && text.isNotEmpty);
    if (!valid) return;
    final value = Color(0xff000000 | int.parse(text, radix: 16));
    setState(() => _hsl = HSLColor.fromColor(value));
    widget.onChanged(value);
  }

  @override
  void didUpdateWidget(covariant NevColorEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.value.toARGB32() & 0xffffff) !=
        (_hsl.toColor().toARGB32() & 0xffffff)) {
      _hsl = HSLColor.fromColor(widget.value);
      _invalid = false;
      _hex.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: NevSpace.xs,
      children: [
        NevField(
          controller: _hex,
          label: strings.stageColorHex,
          onChanged: _type,
        ),
        if (_invalid)
          Text(strings.stageColorHexInvalid, style: context.type.bodySmall),
        ...[
          (
            strings.stageHue,
            _hsl.hue / 360,
            (double value) => _hsl.withHue(value * 360),
          ),
          (strings.stageSaturation, _hsl.saturation, _hsl.withSaturation),
          (strings.stageLightness, _hsl.lightness, _hsl.withLightness),
        ].map(
          (option) => Row(
            children: [
              Expanded(child: Text(option.$1, style: context.type.labelMedium)),
              Expanded(
                child: NevSlider(
                  label: option.$1,
                  value: option.$2,
                  onChanged: (value) => _slide(option.$3(value)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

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
