import '../../core/design_system/nev_interaction.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_choice.dart';
import '../../core/design_system/nev_color_options.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/nev_vault_backdrop.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/security/vault_session.dart';
import '../../l10n/generated/app_localizations.dart';
import 'accent_picker.dart';
import 'appearance_preferences.dart';
import 'security_screen.dart';
import 'institution_screen.dart';
import 'launcher_icon_selector.dart';
import '../vault/logo_discovery.dart';
import '../vault/saved_services_page.dart';
import '../vault/vault_controller.dart';
import '../vault/vault_layout.dart';
import '../vault/category_editor.dart';
import '../generator/generator_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    required this.session,
  });

  final AppearancePreferences preferences;
  final VaultSession session;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return ScreenBody(
      edges: true,
      children: [
        ScreenHeading(
          title: strings.settings,
          subtitle: strings.settingsSubtitle,
        ),
        const SizedBox(height: NevSpace.section),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: NevSpace.sm),
          child: Column(
            children: [
              _SettingsLink(
                icon: NevIcons.palette,
                title: strings.settingsPersonalize,
                subtitle: strings.settingsPersonalizeBody,
                open: () => pushNevKeyPage<void>(
                  context,
                  _AppearancePage(preferences: preferences),
                ),
              ),
              const Divider(height: NevSize.outline),
              _SettingsLink(
                icon: NevIcons.listFilter,
                title: strings.usagePreferences,
                subtitle: strings.usagePreferencesBody,
                open: () => pushNevKeyPage<void>(
                  context,
                  _UsagePage(preferences, session),
                ),
              ),
              const Divider(height: NevSize.outline),
              _SettingsLink(
                icon: NevIcons.globe,
                title: strings.settingsVaultServices,
                subtitle: strings.settingsVaultServicesBody,
                open: () => pushNevKeyPage<void>(
                  context,
                  _ServicesPage(
                    preferences: preferences,
                    controller: session.controller!,
                  ),
                ),
              ),
              const Divider(height: NevSize.outline),
              _SettingsLink(
                icon: NevIcons.shield,
                title: strings.securityOptions,
                subtitle: strings.securityDescription,
                open: () => pushNevKeyPage<void>(
                  context,
                  SecurityScreen(session: session, preferences: preferences),
                ),
              ),
              const Divider(height: NevSize.outline),
              _SettingsLink(
                icon: NevIcons.info,
                title: strings.settingsAbout,
                subtitle: strings.settingsAboutBody,
                open: () => pushNevKeyPage<void>(
                  context,
                  InstitutionAbout(preferences: preferences),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsLink extends StatelessWidget {
  const _SettingsLink({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.open,
  });
  final NevIcons icon;
  final String title;
  final String? subtitle;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => NevListRow(
    leading: IconTile(icon),
    title: title,
    subtitle: subtitle,
    trailing: const NevIcon(NevIcons.chevronRight, size: NevSize.iconSmall),
    onTap: open,
  );
}

class _AppearancePage extends StatelessWidget {
  const _AppearancePage({required this.preferences});
  final AppearancePreferences preferences;

  Future<void> _selectAccent(
    BuildContext context,
    Appearance appearance,
  ) async {
    final choice = await showNevOverlay<AccentSelection>(
      context,
      sheet: true,
      sheetFraction: .88,
      builder: (_) => AccentPicker(appearance: appearance),
    );
    if (choice == null) return;
    if (choice.custom case final custom?) {
      await preferences.setCustomAccent(custom);
    } else {
      await preferences.setAccent(choice.preset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final appearance = preferences.value;
    final themeOptions = {
      AppearanceTheme.system: strings.system,
      AppearanceTheme.light: strings.light,
      AppearanceTheme.dark: strings.dark,
      AppearanceTheme.amoled: strings.amoled,
    };
    final styles = [
      (VisualStyle.classic, NevIcons.layoutGrid, strings.classic),
      (VisualStyle.minimal, NevIcons.alignJustify, strings.minimal),
      (VisualStyle.express, NevIcons.sparkles, strings.express),
    ];
    final description = switch (appearance.style) {
      VisualStyle.classic => strings.classicDescription,
      VisualStyle.minimal => strings.minimalDescription,
      VisualStyle.express => strings.expressDescription,
    };

    return FeaturePage(
      title: strings.settingsPersonalize,
      child: ScreenBody(
        children: [
          const LauncherIconSelector(),
          const SizedBox(height: NevSpace.section),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _PreferenceLabel(icon: NevIcons.sunMoon, label: strings.theme),
                const SizedBox(height: 8),
                Wrap(
                  key: const ValueKey('theme-selector'),
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final option in themeOptions.entries)
                      NevAction(
                        label: option.value,
                        inline: true,
                        selected: option.key == appearance.theme,
                        onTap: () => preferences.setTheme(option.key),
                      ),
                  ],
                ),
                const Divider(height: NevSpace.section),
                _PreferenceLabel(
                  icon: NevIcons.layers,
                  label: strings.visualStyle,
                ),
                const SizedBox(height: 8),
                Wrap(
                  key: const ValueKey('style-selector'),
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final (style, icon, label) in styles)
                      NevAction(
                        label: label,
                        icon: icon,
                        inline: true,
                        selected: style == appearance.style,
                        onTap: () => preferences.setStyle(style),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: context.type.bodySmall?.copyWith(
                    color: context.palette.onSurfaceVariant,
                  ),
                ),
                const Divider(height: NevSpace.section),
                NevListRow(
                  key: const ValueKey('accent-selector'),
                  leading: const IconTile(NevIcons.palette),
                  title: strings.accent,
                  subtitle: appearance.customAccent == null
                      ? accentName(strings, appearance.accent)
                      : strings.colorCustom,
                  trailing: CircleAvatar(
                    radius: NevSpace.sm,
                    backgroundColor:
                        appearance.customAccent ?? appearance.accent.color,
                  ),
                  onTap: () => _selectAccent(context, appearance),
                ),
              ],
            ),
          ),
          const SizedBox(height: NevSpace.section),
          Panel(
            child: Column(
              children: [
                NevSelector(
                  label: strings.credentialColors,
                  value: context.visual.serviceColors
                      ? strings.credentialServiceColors
                      : strings.credentialAppColor,
                  onTap: () async {
                    final value = await pickNevOption<bool>(
                      context,
                      title: strings.credentialColors,
                      selected: context.visual.serviceColors,
                      options: [
                        (value: true, label: strings.credentialServiceColors),
                        (value: false, label: strings.credentialAppColor),
                      ],
                    );
                    if (value != null) {
                      await preferences.setServiceColors(value);
                    }
                  },
                ),
                NevToggleRow(
                  title: Text(strings.gradientVivid),
                  subtitle: Text(strings.gradientVividBody),
                  value: context.visual.vividGradient,
                  onChanged: preferences.setGradient,
                ),
                NevToggleRow(
                  title: Text(strings.compactCardsOption),
                  subtitle: Text(strings.compactCardsBody),
                  value: context.visual.compactCards,
                  onChanged: preferences.setDensity,
                ),
                NevToggleRow(
                  title: Text(strings.reduceGlassOption),
                  subtitle: Text(strings.reduceGlassBody),
                  value: context.visual.reduceGlass,
                  onChanged: preferences.setReducedGlass,
                ),
                NevToggleRow(
                  title: Text(strings.animatedVaultBackdrop),
                  subtitle: Text(strings.animatedVaultBackdropBody),
                  value: context.visual.animatedBackdrop,
                  onChanged: preferences.setAnimatedBackdrop,
                ),
                NevSelector(
                  label: strings.ambientColor,
                  value: preferences.ambientCustomColor != null
                      ? strings.colorCustom
                      : switch (preferences.ambientColor) {
                          final AccentColor accent => accentName(
                            strings,
                            accent,
                          ),
                          null => strings.useAppColor,
                        },
                  onTap: () => showNevOverlay<void>(
                    context,
                    sheet: true,
                    sheetFraction: .78,
                    builder: (_) => _AmbientPicker(preferences),
                  ),
                ),
                NevToggleRow(
                  title: Text(strings.haptics),
                  subtitle: Text(strings.hapticsDescription),
                  value: appearance.haptics,
                  onChanged: preferences.setHaptics,
                ),
              ],
            ),
          ),
          const SizedBox(height: NevSpace.section),
          NevAction(
            label: strings.resetAppearance,
            icon: NevIcons.refreshCw,
            onTap: () async {
              final reset = await showNevConfirmation(
                context,
                title: strings.resetAppearance,
                message: strings.resetAppearanceBody,
                confirmLabel: strings.resetAppearance,
                destructive: false,
              );
              if (reset) await preferences.resetAppearance();
            },
          ),
        ],
      ),
    );
  }
}

class _UsagePage extends StatelessWidget {
  const _UsagePage(this.preferences, this.session);

  final AppearancePreferences preferences;
  final VaultSession session;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final orders = {
      VaultOrder.alphabetical: strings.orderAlphabetical,
      VaultOrder.recent: strings.orderRecent,
      VaultOrder.category: strings.orderCategory,
    };
    return FeaturePage(
      title: strings.usagePreferences,
      child: ListenableBuilder(
        listenable: preferences,
        builder: (context, _) => ScreenBody(
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: NevSpace.md,
                children: [
                  NevSelector(
                    label: strings.vaultOrganization,
                    value: orders[preferences.vaultOrder]!,
                    onTap: () async {
                      final order = await pickNevOption<VaultOrder>(
                        context,
                        title: strings.vaultOrganization,
                        selected: preferences.vaultOrder,
                        options: [
                          for (final entry in orders.entries)
                            (value: entry.key, label: entry.value),
                        ],
                      );
                      if (order != null) await preferences.setVaultOrder(order);
                    },
                  ),
                  if (session.controller case final controller?)
                    NevListRow(
                      title: strings.stageCategoryManage,
                      leading: const IconTile(NevIcons.layers),
                      trailing: const NevIcon(
                        NevIcons.chevronRight,
                        size: NevSize.iconSmall,
                      ),
                      onTap: () => pushNevKeyPage<void>(
                        context,
                        CategoryManagementPage(controller: controller),
                      ),
                    ),
                  SectionTitle(strings.carouselStyle),
                  IntrinsicHeight(
                    child: Row(
                      spacing: NevSpace.sm,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: NevChoice(
                            label: strings.carouselHorizontal,
                            icon: NevIcons.columns2,
                            selected:
                                preferences.carouselAxis == Axis.horizontal,
                            onTap: () =>
                                preferences.setCarouselAxis(Axis.horizontal),
                          ),
                        ),
                        Expanded(
                          child: NevChoice(
                            label: strings.carouselVertical,
                            icon: NevIcons.rows2,
                            selected: preferences.carouselAxis == Axis.vertical,
                            onTap: () =>
                                preferences.setCarouselAxis(Axis.vertical),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientPicker extends StatefulWidget {
  const _AmbientPicker(this.preferences);

  final AppearancePreferences preferences;

  @override
  State<_AmbientPicker> createState() => _AmbientPickerState();
}

class _AmbientPickerState extends State<_AmbientPicker> {
  late AccentColor? _preset = widget.preferences.ambientColor;
  late Color? _custom = widget.preferences.ambientCustomColor;
  late final _previewColor = ValueNotifier(_custom ?? _preset?.color);
  bool _valid = true;

  @override
  void dispose() {
    _previewColor.dispose();
    super.dispose();
  }

  void _choose(AccentColor? value) => setState(() {
    _previewColor.value = value?.color;
    _preset = value;
    _custom = null;
    _valid = true;
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final color = _custom ?? _preset?.color;
    return NevSheetPage(
      title: strings.ambientColor,
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: NevSpace.sm),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(context.tokens.radius),
            child: SizedBox(
              height: 102,
              child: ValueListenableBuilder(
                valueListenable: _previewColor,
                builder: (_, preview, _) =>
                    NevVaultBackdrop(preview: true, previewSeed: preview),
              ),
            ),
          ),
          const SizedBox(height: NevSpace.sm),
          NevAction(
            label: strings.useAppColor,
            selected: color == null,
            onTap: () => _choose(null),
          ),
          NevAction(
            label: strings.colorCustom,
            selected: _custom != null,
            onTap: () => setState(() {
              _custom ??= color ?? context.visual.seed;
              _previewColor.value = _custom;
              _preset = null;
            }),
          ),
          const SizedBox(height: NevSpace.sm),
          if (_custom case final custom?)
            NevColorEditor(
              value: custom,
              onChanged: (value) {
                _custom = value;
                _previewColor.value = value;
              },
              onValidityChanged: (valid) => setState(() => _valid = valid),
            )
          else
            NevColorGrid(
              swatches: [
                for (final accent in AccentColor.values)
                  NevColorSwatch(
                    label: accentName(strings, accent),
                    colors: [accent.color],
                    selected: _preset == accent,
                    onTap: () => _choose(accent),
                  ),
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
            compact: true,
            tone: NevActionTone.accent,
            onTap: !_valid
                ? null
                : () async {
                    final preferences = widget.preferences;
                    if (_custom case final custom?) {
                      await preferences.setCustomAmbientColor(custom);
                    } else {
                      await preferences.setAmbientColor(_preset);
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
          ),
        ],
      ),
    );
  }
}

class _ServicesPage extends StatelessWidget {
  const _ServicesPage({required this.preferences, required this.controller});
  final AppearancePreferences preferences;
  final VaultController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final lookup = LogoLookupScope.of(context);
    return FeaturePage(
      title: strings.settingsVaultServices,
      child: ScreenBody(
        children: [
          Panel(
            child: NevToggleRow(
              secondary: const IconTile(NevIcons.globe, size: 36),
              title: Text(strings.logosOnline),
              subtitle: Text(strings.logosOnlinePrivacy),
              value: lookup?.enabled ?? false,
              onChanged: lookup?.discovery == null
                  ? null
                  : preferences.setOnlineLogos,
            ),
          ),
          const SizedBox(height: NevSpace.section),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: NevSpace.sm),
            child: _SettingsLink(
              icon: NevIcons.layers,
              title: strings.savedServicesTitle,
              open: () => pushNevKeyPage<void>(
                context,
                SavedServicesPage(controller: controller),
              ),
            ),
          ),
          const SizedBox(height: NevSpace.section),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: NevSpace.sm),
            child: _SettingsLink(
              icon: NevIcons.shuffle,
              title: strings.generator,
              open: () => pushNevKeyPage<void>(
                context,
                FeaturePage(
                  title: strings.generator,
                  child: GeneratorScreen(
                    clipboardSeconds: preferences.clipboardSeconds,
                    onFeedback: preferences.pulse,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreferenceLabel extends StatelessWidget {
  const _PreferenceLabel({required this.icon, required this.label});

  final NevIcons icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      NevIcon(
        icon,
        size: NevSize.icon,
        color: context.palette.onSurfaceVariant,
      ),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: context.type.titleMedium)),
    ],
  );
}
