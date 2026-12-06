import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/nevkey_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/security/vault_session.dart';
import '../../core/design_system/surfaces.dart';
import 'security_screen.dart';
import 'appearance_preferences.dart';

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
    final appearance = preferences.value;
    final spacing = context.tokens.spacing;

    return ScreenBody(
      children: [
        ScreenHeading(
          title: strings.settings,
          subtitle: strings.settingsSubtitle,
        ),
        SizedBox(height: spacing + 8),
        SectionTitle(strings.appearance),
        const SizedBox(height: 10),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PreferenceLabel(icon: LucideIcons.sunMoon, label: strings.theme),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final (theme, label) in [
                    (AppearanceTheme.system, strings.system),
                    (AppearanceTheme.light, strings.light),
                    (AppearanceTheme.dark, strings.dark),
                    (AppearanceTheme.amoled, strings.amoled),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: appearance.theme == theme,
                      showCheckmark: false,
                      onSelected: (selected) {
                        if (selected) preferences.setTheme(theme);
                      },
                    ),
                ],
              ),
              const Divider(height: 25),
              _PreferenceLabel(
                icon: LucideIcons.layers,
                label: strings.visualStyle,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final (style, icon, label) in [
                    (
                      VisualStyle.classic,
                      LucideIcons.layoutGrid,
                      strings.classic,
                    ),
                    (
                      VisualStyle.minimal,
                      LucideIcons.alignJustify,
                      strings.minimal,
                    ),
                    (
                      VisualStyle.express,
                      LucideIcons.sparkles,
                      strings.express,
                    ),
                  ])
                    ChoiceChip(
                      avatar: Icon(icon, size: 15),
                      label: Text(label),
                      selected: appearance.style == style,
                      showCheckmark: false,
                      onSelected: (selected) {
                        if (selected) preferences.setStyle(style);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                switch (appearance.style) {
                  VisualStyle.classic => strings.classicDescription,
                  VisualStyle.minimal => strings.minimalDescription,
                  VisualStyle.express => strings.expressDescription,
                },
                style: context.type.bodySmall?.copyWith(
                  color: context.palette.onSurfaceVariant,
                ),
              ),
              const Divider(height: 25),
              _PreferenceLabel(
                icon: LucideIcons.palette,
                label: strings.accent,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 2,
                children: [
                  for (final (accent, label) in [
                    (AccentColor.blue, strings.blue),
                    (AccentColor.teal, strings.teal),
                    (AccentColor.violet, strings.violet),
                  ])
                    ChoiceChip(
                      avatar: ExcludeSemantics(
                        child: CircleAvatar(
                          backgroundColor: accent.color,
                          radius: 7,
                        ),
                      ),
                      label: Text(label),
                      selected: appearance.accent == accent,
                      showCheckmark: false,
                      onSelected: (selected) {
                        if (selected) preferences.setAccent(accent);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: spacing + 4),
        SectionTitle(strings.interaction),
        const SizedBox(height: 10),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: SwitchListTile(
            secondary: const Icon(LucideIcons.vibrate, size: 21),
            title: Text(strings.haptics),
            subtitle: Text(strings.hapticsDescription),
            value: appearance.haptics,
            onChanged: preferences.setHaptics,
          ),
        ),
        SizedBox(height: spacing + 4),
        Panel(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(LucideIcons.shield),
            title: Text(strings.securityTitle),
            subtitle: Text(strings.securityDescription),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => pushNevKeyPage<void>(
              context,
              SecurityScreen(session: session, preferences: preferences),
            ),
          ),
        ),
      ],
    );
  }
}

class _PreferenceLabel extends StatelessWidget {
  const _PreferenceLabel({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      ExcludeSemantics(
        child: Icon(icon, size: 17, color: context.palette.primary),
      ),
      const SizedBox(width: 8),
      Expanded(child: Text(label, style: context.type.titleMedium)),
    ],
  );
}
