import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_color_options.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_interaction.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'appearance_preferences.dart';

typedef AccentSelection = ({AccentColor preset, Color? custom});

class AccentPicker extends StatefulWidget {
  const AccentPicker({super.key, required this.appearance});

  final Appearance appearance;

  @override
  State<AccentPicker> createState() => _AccentPickerState();
}

class _AccentPickerState extends State<AccentPicker> {
  late AccentColor _preset = widget.appearance.accent;
  late bool _custom = widget.appearance.customAccent != null;
  late Color _color = widget.appearance.customAccent ?? _preset.color;
  bool _valid = true;
  late final _previewColor = ValueNotifier(_color);

  @override
  void dispose() {
    _previewColor.dispose();
    super.dispose();
  }

  void _selectPreset(AccentColor preset) => setState(() {
    _custom = false;
    _preset = preset;
    _valid = true;
    _color = preset.color;
    _previewColor.value = _color;
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final appearance = widget.appearance;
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

    return NevSheetPage(
      title: strings.accent,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
        children: [
          ValueListenableBuilder(
            valueListenable: _previewColor,
            builder: (context, color, child) {
              final sampleTheme = NevKeyTheme.build(
                (
                  theme: appearance.theme,
                  style: appearance.style,
                  accent: _preset,
                  customAccent: _custom ? color : null,
                  haptics: appearance.haptics,
                ),
                brightness: Theme.of(context).brightness,
                amoled: appearance.theme == AppearanceTheme.amoled,
              );
              return Theme(data: sampleTheme, child: child!);
            },
            child: Builder(
              builder: (context) => Panel(
                padding: EdgeInsets.zero,
                child: NevListRow(
                  leading: const IconTile(NevIcons.keyRound),
                  title: strings.colorPreview,
                  trailing: CircleAvatar(
                    radius: NevSpace.sm,
                    backgroundColor: context.solidAccent,
                  ),
                ),
              ),
            ),
          ),
          NevAction(
            label: strings.colorReset,
            inline: true,
            onTap: () => _selectPreset(AccentColor.blue),
          ),
          NevToggleRow(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.colorCustom),
            value: _custom,
            onChanged: (value) => setState(() {
              _custom = value;
              _valid = true;
            }),
          ),
          if (_custom)
            NevColorEditor(
              fieldKey: const ValueKey('accent-hex'),
              value: _color,
              onChanged: (value) {
                _color = value;
                _previewColor.value = value;
              },
              onValidityChanged: (valid) => setState(() => _valid = valid),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (family, accents) in groups) ...[
                  Text(family, style: context.type.labelLarge),
                  NevColorGrid(
                    swatches: [
                      for (final accent in accents)
                        NevColorSwatch(
                          label: accentName(strings, accent),
                          colors: [accent.color],
                          selected: accent == _preset,
                          onTap: () => _selectPreset(accent),
                        ),
                    ],
                  ),
                  const SizedBox(height: NevSpace.md),
                ],
              ],
            ),
        ],
      ),
      actions: NevActionStrip(
        actions: [
          NevAction(
            label: strings.cancel,
            compact: true,
            onTap: () => Navigator.pop(context),
          ),
          NevAction(
            label: strings.applyColor,
            tone: NevActionTone.accent,
            compact: true,
            onTap: !_valid
                ? null
                : () => Navigator.pop(context, (
                    preset: _preset,
                    custom: _custom ? _color : null,
                  )),
          ),
        ],
      ),
    );
  }
}
