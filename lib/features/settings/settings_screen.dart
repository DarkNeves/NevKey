import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nev_controls.dart';
import '../../core/design_system/nev_icons.dart';
import '../../core/design_system/nev_overlays.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../core/design_system/surfaces.dart';
import '../../core/security/vault_session.dart';
import '../../l10n/generated/app_localizations.dart';
import 'accent_picker.dart';
import 'appearance_preferences.dart';
import 'security_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    required this.session,
  });

  final AppearancePreferences preferences;
  final VaultSession session;

  Future<void> _selectAccent(
    BuildContext context,
    Appearance appearance,
  ) async {
    final choice = await showNevOverlay<AccentSelection>(
      context,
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
    final spacing = context.tokens.spacing;

    return ScreenBody(
      children: [
        ScreenHeading(
          title: strings.settings,
          subtitle: strings.settingsSubtitle,
        ),
        SizedBox(height: spacing + 10),
        SectionTitle(strings.appearance),
        const SizedBox(height: 9),
        Panel(
          tint: context.palette.primary,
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
              Divider(height: 25, color: context.tokens.line),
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
              Divider(height: 25, color: context.tokens.line),
              _PreferenceRow(
                key: const ValueKey('accent-selector'),
                icon: NevIcons.palette,
                title: strings.accent,
                subtitle: appearance.customAccent == null
                    ? accentName(strings, appearance.accent)
                    : strings.colorCustom,
                valueColor: appearance.customAccent ?? appearance.accent.color,
                onTap: () => _selectAccent(context, appearance),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing + 9),
        SectionTitle(strings.securityTitle),
        const SizedBox(height: 9),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: _PreferenceRow(
            icon: NevIcons.shield,
            title: strings.securityOptions,
            subtitle: strings.securityDescription,
            onTap: () => pushNevKeyPage<void>(
              context,
              SecurityScreen(session: session, preferences: preferences),
            ),
          ),
        ),
        SizedBox(height: spacing + 9),
        SectionTitle(strings.preferencesTitle),
        const SizedBox(height: 9),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: SwitchListTile(
            secondary: const IconTile(NevIcons.vibrate, size: 36),
            title: Text(strings.haptics),
            subtitle: Text(strings.hapticsDescription),
            value: appearance.haptics,
            onChanged: preferences.setHaptics,
          ),
        ),
      ],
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
      NevIcon(icon, size: 17, color: context.palette.primary),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: context.type.titleMedium)),
    ],
  );
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.valueColor,
  });

  final NevIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 58),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              IconTile(icon, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.type.titleSmall),
                    Text(
                      subtitle,
                      style: context.type.bodySmall?.copyWith(
                        color: context.palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (valueColor case final swatch?) ...[
                const SizedBox(width: 8),
                CircleAvatar(radius: 8, backgroundColor: swatch),
              ],
              const SizedBox(width: 6),
              NevIcon(
                NevIcons.chevronRight,
                size: 17,
                color: context.palette.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
