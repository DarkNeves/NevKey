import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/appearance.dart';
import '../../core/design_system/nev_color_options.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_credential.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'credential_brand.dart';
import 'service_appearance.dart';
import 'service_catalog.dart';
import 'vault_account.dart';
import 'vault_widgets.dart';

typedef CardColorSelection = ({
  AccountCardColor? color,
  int? icon,
  int? detail,
  int? text,
});

enum _Target { surface, icon, detail, text }

enum _Surface { automatic, solid, gradient }

enum _Ink { automatic, white, black, custom }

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
  late int? _icon = widget.appearance.iconColor;
  late int? _detail = widget.appearance.detailColor;
  late int? _text = widget.appearance.textColor;
  late bool _customText = _text != null && _text != 0xffffff && _text != 0;
  NevCredentialPalette? _sampled;
  _Target _target = _Target.surface;
  bool _editEnd = false;
  bool _showEditor = false;
  bool _validColor = true;
  final _previewRevision = ValueNotifier(0);

  @override
  void dispose() {
    _previewRevision.dispose();
    super.dispose();
  }

  void _validateColor(bool valid) => setState(() => _validColor = valid);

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

  int _rgb(Color value) => value.toARGB32() & 0xffffff;
  AccountCardColor _solid(int value) =>
      (primary: value, middle: null, end: null);

  void _surfaceColor(Color value) {
    final previous = _selection!;
    final primary = _editEnd ? previous.primary : _rgb(value);
    final end = _editEnd ? _rgb(value) : previous.end;
    _selection = (
      primary: primary,
      middle: end == null
          ? null
          : _rgb(Color.lerp(accountInk(primary), accountInk(end), .5)!),
      end: end,
    );
    _previewRevision.value++;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final resolved = switch (widget.appearance.logo.source) {
      AccountLogoSource.automatic => ServiceCatalog.identify(
        id: widget.serviceId,
        name: widget.service,
        website: widget.appearance.website,
      )?.id,
      AccountLogoSource.catalog => widget.appearance.logo.catalogId,
      _ => null,
    };
    final fallback =
        (context.visual.serviceColors
            ? _sampled ?? catalogCredentialPalette(resolved)
            : null) ??
        NevCredentialPalette.fromSeed(context.visual.seed);
    NevCredentialPalette base() =>
        customCredentialPalette(_selection) ?? fallback;
    final targets = {
      _Target.surface: strings.stageColorSurface,
      _Target.icon: strings.stageColorIcon,
      _Target.detail: strings.stageColorDetails,
      _Target.text: strings.stageColorText,
    };
    return NevSheetPage(
      title: strings.cardColor,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
        children: [
          ListenableBuilder(
            listenable: _previewRevision,
            builder: (context, _) {
              final preview = ServiceAppearance(
                website: widget.appearance.website,
                logo: widget.appearance.logo,
                cardColor: _selection,
                iconColor: _icon,
                detailColor: _detail,
                textColor: _text,
              );
              final tones = applyCredentialInks(base(), preview);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                            appearance: preview,
                            iconSurface: tones.top,
                            credentialInk: tones.text,
                            size: NevSize.action,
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
                          ExcludeSemantics(
                            child: NevIcon(NevIcons.copy, color: tones.details),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (tones.hasLowTextContrast(context.visual.vividGradient))
                    Padding(
                      padding: const EdgeInsets.only(top: NevSpace.xs),
                      child: Text(
                        strings.stageColorContrast,
                        style: context.type.bodySmall,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: NevSpace.md),
          NevSelector(
            label: strings.cardColor,
            value: targets[_target]!,
            onTap: () async {
              FocusManager.instance.primaryFocus?.unfocus();
              final target = await pickNevOption<_Target>(
                context,
                title: strings.cardColor,
                selected: _target,
                waitForExit: true,
                options: [
                  for (final option in targets.entries)
                    (value: option.key, label: option.value),
                ],
              );
              if (mounted && target != null && target != _target) {
                setState(() {
                  _target = target;
                  _validColor = true;
                });
              }
            },
          ),
          const SizedBox(height: NevSpace.sm),
          if (_target == _Target.surface)
            ..._surfaceOptions(strings)
          else
            ..._inkOptions(strings, base()),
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
            onTap: !_validColor
                ? null
                : () => Navigator.pop<CardColorSelection>(context, (
                    color: _selection,
                    icon: _icon,
                    detail: _detail,
                    text: _text,
                  )),
          ),
        ],
      ),
    );
  }

  List<Widget> _surfaceOptions(AppLocalizations strings) {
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
    final modes = {
      _Surface.automatic: strings.cardAutomatic,
      _Surface.solid: strings.cardSolid,
      _Surface.gradient: strings.cardGradient,
    };
    final color = _selection;
    final mode = color == null
        ? _Surface.automatic
        : color.end == null
        ? _Surface.solid
        : _Surface.gradient;
    final options = mode == _Surface.gradient
        ? gradients
        : [
            for (final accent in AccentColor.values)
              (accentName(strings, accent), _solid(_rgb(accent.color))),
          ];
    return [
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
              onTap: () {
                if (mode == option.key) return;
                setState(() {
                  _showEditor = false;
                  _validColor = true;
                  _editEnd = false;
                  _selection = switch (option.key) {
                    _Surface.automatic => null,
                    _Surface.solid => _solid(_rgb(AccentColor.blue.color)),
                    _Surface.gradient => gradients.first.$2,
                  };
                });
              },
            ),
        ],
      ),
      if (color != null) ...[
        const SizedBox(height: NevSpace.sm),
        if (!_showEditor)
          NevColorGrid(
            swatches: [
              for (final (label, option) in options)
                NevColorSwatch(
                  label: label,
                  selected: color == option,
                  colors: [
                    accountInk(option.primary)!,
                    if (option.middle case final middle?) accountInk(middle)!,
                    if (option.end case final end?) accountInk(end)!,
                  ],
                  onTap: () => setState(() {
                    _selection = option;
                    _showEditor = false;
                    _validColor = true;
                  }),
                ),
            ],
          ),
        if (color.end != null)
          NevActionStrip(
            actions: [
              NevAction(
                label: strings.stageColorStart,
                compact: true,
                selected: _showEditor && !_editEnd,
                onTap: () => setState(() {
                  _validColor = true;
                  _showEditor = !_showEditor || _editEnd;
                  _editEnd = false;
                }),
              ),
              NevAction(
                label: strings.stageColorEnd,
                compact: true,
                selected: _showEditor && _editEnd,
                onTap: () => setState(() {
                  _validColor = true;
                  _showEditor = !_showEditor || !_editEnd;
                  _editEnd = true;
                }),
              ),
            ],
          )
        else
          NevAction(
            label: strings.stageColorCustom,
            compact: true,
            selected: _showEditor,
            onTap: () => setState(() {
              _showEditor = !_showEditor;
              _validColor = true;
            }),
          ),
        if (_showEditor) ...[
          const SizedBox(height: NevSpace.sm),
          NevColorEditor(
            key: ValueKey(_editEnd),
            value: accountInk(_editEnd ? color.end : color.primary)!,
            onChanged: _surfaceColor,
            onValidityChanged: _validateColor,
          ),
        ],
      ],
    ];
  }

  List<Widget> _inkOptions(
    AppLocalizations strings,
    NevCredentialPalette base,
  ) {
    final active = switch (_target) {
      _Target.icon => _icon,
      _Target.detail => _detail,
      _Target.text => _text,
      _Target.surface => null,
    };
    final mode = switch (active) {
      null => _Ink.automatic,
      0xffffff when _target == _Target.text && !_customText => _Ink.white,
      0 when _target == _Target.text && !_customText => _Ink.black,
      _ => _Ink.custom,
    };
    final options = {
      _Ink.automatic: strings.cardAutomatic,
      if (_target == _Target.text) _Ink.white: strings.stageColorWhite,
      if (_target == _Target.text) _Ink.black: strings.stageColorBlack,
      _Ink.custom: strings.stageColorCustom,
    };
    void setInk(int? value) {
      switch (_target) {
        case _Target.icon:
          _icon = value;
        case _Target.detail:
          _detail = value;
        case _Target.text:
          _text = value;
        case _Target.surface:
          break;
      }
      _previewRevision.value++;
    }

    return [
      Wrap(
        spacing: NevSpace.sm,
        runSpacing: NevSpace.xs,
        children: [
          for (final option in options.entries)
            NevAction(
              label: option.value,
              compact: true,
              inline: true,
              selected: option.key == mode,
              onTap: () {
                if (option.key == mode) return;
                _validColor = true;
                if (_target == _Target.text) {
                  _customText = option.key == _Ink.custom;
                }
                setState(
                  () => setInk(switch (option.key) {
                    _Ink.automatic => null,
                    _Ink.white => 0xffffff,
                    _Ink.black => 0,
                    _Ink.custom =>
                      active ??
                          _rgb(
                            _target == _Target.detail
                                ? base.details
                                : base.foreground,
                          ),
                  }),
                );
              },
            ),
        ],
      ),
      if (mode == _Ink.custom) ...[
        const SizedBox(height: NevSpace.sm),
        NevColorEditor(
          key: ValueKey(_target),
          value: accountInk(active)!,
          onChanged: (value) => setInk(_rgb(value)),
          onValidityChanged: _validateColor,
        ),
      ],
    ];
  }
}
