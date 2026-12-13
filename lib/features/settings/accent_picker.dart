import '../../core/design_system/nev_interaction.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'appearance_preferences.dart';

typedef AccentSelection = ({AccentColor preset, Color? custom});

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

class AccentPicker extends StatefulWidget {
  const AccentPicker({super.key, required this.appearance});

  final Appearance appearance;

  @override
  State<AccentPicker> createState() => _AccentPickerState();
}

class _AccentPickerState extends State<AccentPicker> {
  late AccentColor _preset = widget.appearance.accent;
  late bool _custom = widget.appearance.customAccent != null;
  late HSLColor _color = HSLColor.fromColor(
    widget.appearance.customAccent ?? _preset.color,
  );
  late final TextEditingController _hex = TextEditingController(
    text: _hexOf(_color.toColor()),
  );
  bool _valid = true;

  static String _hexOf(Color color) => (color.toARGB32() & 0xFFFFFF)
      .toRadixString(16)
      .padLeft(6, '0')
      .toUpperCase();

  void _selectPreset(AccentColor preset) => setState(() {
    _custom = false;
    _preset = preset;
    _valid = true;
    _updateColor(HSLColor.fromColor(preset.color));
  });

  void _updateColor(HSLColor color) {
    _color = color;
    _hex.text = _hexOf(color.toColor());
  }

  void _parse(String input) {
    final rgb = input.trim().replaceFirst('#', '');
    setState(() {
      _valid = RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(rgb);
      if (_valid) {
        _color = HSLColor.fromColor(
          Color(0xFF000000 | int.parse(rgb, radix: 16)),
        );
      }
    });
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final appearance = widget.appearance;
    final custom = _custom ? _color.toColor() : null;
    final sampleTheme = NevKeyTheme.build(
      (
        theme: appearance.theme,
        style: appearance.style,
        accent: _preset,
        customAccent: custom,
        haptics: appearance.haptics,
      ),
      brightness: Theme.of(context).brightness,
      amoled: appearance.theme == AppearanceTheme.amoled,
    );

    final groups = [
      (
        strings.colorBlues,
        <AccentColor>[
          AccentColor.blue,
          AccentColor.ocean,
          AccentColor.indigo,
          AccentColor.sapphire,
          AccentColor.royal,
          AccentColor.sky,
          AccentColor.denim,
        ],
      ),
      (
        strings.colorGreens,
        <AccentColor>[
          AccentColor.teal,
          AccentColor.emerald,
          AccentColor.petroleum,
          AccentColor.turquoise,
          AccentColor.mint,
          AccentColor.jade,
          AccentColor.forest,
          AccentColor.olive,
        ],
      ),
      (
        strings.colorPurples,
        <AccentColor>[
          AccentColor.violet,
          AccentColor.purple,
          AccentColor.lavender,
          AccentColor.plum,
          AccentColor.amethyst,
          AccentColor.orchid,
        ],
      ),
      (
        strings.colorPinks,
        <AccentColor>[
          AccentColor.pink,
          AccentColor.raspberry,
          AccentColor.rose,
          AccentColor.magenta,
        ],
      ),
      (
        strings.colorReds,
        <AccentColor>[
          AccentColor.red,
          AccentColor.ruby,
          AccentColor.garnet,
          AccentColor.scarlet,
        ],
      ),
      (
        strings.colorOranges,
        <AccentColor>[
          AccentColor.coral,
          AccentColor.tangerine,
          AccentColor.apricot,
          AccentColor.copper,
        ],
      ),
      (
        strings.colorYellows,
        <AccentColor>[
          AccentColor.amber,
          AccentColor.gold,
          AccentColor.marigold,
          AccentColor.sand,
        ],
      ),
      (
        strings.colorNeutrals,
        <AccentColor>[
          AccentColor.slate,
          AccentColor.graphite,
          AccentColor.stone,
          AccentColor.ink,
        ],
      ),
    ];
    return NevDialog(
      title: Text(strings.accent),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (family, accents) in groups) ...[
            Text(family, style: context.type.labelLarge),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final accent in accents)
                  Semantics(
                    selected: !_custom && accent == _preset,
                    child: NevIconButton(
                      tooltip: accentName(strings, accent),
                      constraints: const BoxConstraints.tightFor(
                        width: NevSize.touch,
                        height: NevSize.touch,
                      ),
                      onPressed: () => _selectPreset(accent),
                      icon: Container(
                        width: 31,
                        height: 31,
                        decoration: BoxDecoration(
                          color: accent.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.tokens.line),
                        ),
                        child: !_custom && accent == _preset
                            ? NevIcon(
                                NevIcons.check,
                                size: 19,
                                color: accent.color.computeLuminance() > .28
                                    ? Colors.black
                                    : Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: NevSpace.md),
          ],
          NevToggleRow(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.colorCustom),
            value: _custom,
            onChanged: (value) => setState(() {
              _custom = value;
              _valid = true;
              _updateColor(value ? _color : HSLColor.fromColor(_preset.color));
            }),
          ),
          if (_custom) ...[
            const SizedBox(height: 8),
            TextField(
              contextMenuBuilder: nevTextMenu,
              key: const ValueKey('accent-hex'),
              controller: _hex,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: strings.colorHex,
                prefixText: '#',
                errorText: _valid ? null : strings.colorInvalid,
              ),
              onChanged: _parse,
            ),
            const SizedBox(height: 10),
            for (final (label, value, max, update) in [
              (strings.hue, _color.hue, 360.0, _color.withHue),
              (
                strings.saturation,
                _color.saturation,
                1.0,
                _color.withSaturation,
              ),
              (strings.lightness, _color.lightness, 1.0, _color.withLightness),
            ])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.type.labelMedium),
                  NevSlider(
                    value: value,
                    max: max,
                    semanticFormatterCallback: (value) =>
                        '$label ${(value / max * 100).round()}%',
                    onChanged: (value) => setState(() {
                      _valid = true;
                      _updateColor(update(value));
                    }),
                  ),
                ],
              ),
          ],
          const SizedBox(height: 10),
          Theme(
            data: sampleTheme,
            child: Builder(
              builder: (context) => Panel(
                padding: EdgeInsets.zero,
                child: NevListRow(
                  leading: const IconTile(NevIcons.keyRound),
                  title: strings.colorPreview,
                  trailing: CircleAvatar(
                    radius: NevSpace.sm,
                    backgroundColor: context.palette.primary,
                  ),
                ),
              ),
            ),
          ),
          NevAlertAction(
            label: strings.colorReset,
            color: context.palette.primary,
            onTap: () => _selectPreset(AccentColor.blue),
          ),
        ],
      ),
      actions: [
        NevAlertAction(
          label: strings.cancel,
          color: context.palette.onSurface,
          onTap: () => Navigator.pop(context),
        ),
        NevAction(
          inline: true,
          tone: NevActionTone.accent,
          onTap: !_valid
              ? null
              : () => Navigator.pop(context, (preset: _preset, custom: custom)),
          label: strings.applyColor,
        ),
      ],
    );
  }
}
