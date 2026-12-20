import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/nev_color_options.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_credential.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'credential_brand.dart';
import 'service_appearance.dart';
import 'service_catalog.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';
import '../../core/design_system/appearance.dart';

typedef CardColorSelection = ({AccountCardColor? color});

enum _ColorMode { automatic, solid, gradient }

class CardColorPicker extends StatefulWidget {
  const CardColorPicker({
    super.key,
    required this.service,
    required this.serviceId,
    required this.category,
    required this.appearance,
  });

  final String service;
  final String? serviceId;
  final AccountCategory category;
  final ServiceAppearance appearance;

  @override
  State<CardColorPicker> createState() => _CardColorPickerState();
}

class _CardColorPickerState extends State<CardColorPicker> {
  late AccountCardColor? _selection = widget.appearance.cardColor;
  NevCredentialPalette? _sampled;

  @override
  void initState() {
    super.initState();
    if (widget.appearance.logo.image case final image?) {
      unawaited(
        sampleCredentialPalette(image).then((palette) {
          if (mounted) setState(() => _sampled = palette);
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final modes = {
      _ColorMode.automatic: strings.cardAutomatic,
      _ColorMode.solid: strings.cardSolid,
      _ColorMode.gradient: strings.cardGradient,
    };
    final gradients = <(String, AccountCardColor)>[
      (
        strings.cardGradientOcean,
        (primary: 0x25588d, middle: 0x136878, end: 0x162f4d),
      ),
      (
        strings.cardGradientForest,
        (primary: 0x2e684d, middle: 0x215847, end: 0x172f24),
      ),
      (
        strings.cardGradientOrchid,
        (primary: 0x6853a8, middle: 0x78376e, end: 0x392956),
      ),
      (
        strings.cardGradientDusk,
        (primary: 0x974c45, middle: 0x89334f, end: 0x47274d),
      ),
      (
        strings.cardGradientSlate,
        (primary: 0x526178, middle: 0x3c4554, end: 0x1b2434),
      ),
    ];
    final solid = <(String, AccountCardColor)>[
      for (final accent in AccentColor.values)
        (
          accentName(strings, accent),
          (
            primary: accent.color.toARGB32() & 0xffffff,
            middle: null,
            end: null,
          ),
        ),
    ];
    final selected = _selection;
    final mode = selected == null
        ? _ColorMode.automatic
        : selected.middle == null
        ? _ColorMode.solid
        : _ColorMode.gradient;
    final resolved =
        widget.appearance.logo.catalogId ??
        ServiceCatalog.identify(
          id: widget.serviceId,
          name: widget.service,
          website: widget.appearance.website,
        )?.id;
    final tones =
        customCredentialPalette(selected) ??
        (context.visual.serviceColors
            ? _sampled ?? catalogCredentialPalette(resolved)
            : null) ??
        NevCredentialPalette.fromSeed(context.visual.seed);
    final options = mode == _ColorMode.gradient ? gradients : solid;
    return NevSheetPage(
      title: strings.cardColor,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
        children: [
          NevCredentialSurface(
            palette: tones,
            child: Padding(
              padding: const EdgeInsets.all(NevSpace.md),
              child: Row(
                spacing: NevSpace.md,
                children: [
                  ServiceBadge(
                    category: widget.category,
                    serviceId: widget.serviceId,
                    serviceName: widget.service,
                    appearance: widget.appearance,
                    size: 52,
                  ),
                  Expanded(
                    child: Text(
                      widget.service.isEmpty
                          ? strings.carouselAccount
                          : widget.service,
                      style: context.type.titleMedium?.copyWith(
                        color: tones.foreground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: NevSpace.md),
          Wrap(
            spacing: NevSpace.sm,
            runSpacing: NevSpace.xs,
            children: [
              for (final option in modes.entries)
                NevAction(
                  label: option.value,
                  compact: true,
                  inline: true,
                  selected: mode == option.key,
                  onTap: () => setState(() {
                    if (mode == option.key) return;
                    _selection = switch (option.key) {
                      _ColorMode.automatic => null,
                      _ColorMode.solid => solid.first.$2,
                      _ColorMode.gradient => gradients.first.$2,
                    };
                  }),
                ),
            ],
          ),
          if (mode != _ColorMode.automatic) ...[
            const SizedBox(height: NevSpace.sm),
            Wrap(
              spacing: NevSpace.xs,
              runSpacing: NevSpace.xs,
              children: [
                for (final (label, color) in options)
                  NevColorSwatch(
                    label: label,
                    selected: color == selected,
                    colors: [
                      for (final value in [
                        color.primary,
                        color.middle,
                        color.end,
                      ])
                        if (value != null) Color(0xff000000 | value),
                    ],
                    onTap: () => setState(() => _selection = color),
                  ),
              ],
            ),
          ],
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
            label: strings.confirmChoice,
            compact: true,
            tone: NevActionTone.accent,
            onTap: () =>
                Navigator.pop<CardColorSelection>(context, (color: _selection)),
          ),
        ],
      ),
    );
  }
}
