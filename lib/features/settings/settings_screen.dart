import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components.dart';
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

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final appearance = preferences.value;
    final spacing = context.tokens.spacing;
    final themes = {
      AppearanceTheme.system: strings.system,
      AppearanceTheme.light: strings.light,
      AppearanceTheme.dark: strings.dark,
      AppearanceTheme.amoled: strings.amoled,
    };
    final styles = {
      VisualStyle.classic: strings.classic,
      VisualStyle.minimal: strings.minimal,
      VisualStyle.express: strings.express,
    };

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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NevSelector(
                key: const ValueKey('theme-selector'),
                label: strings.theme,
                value: themes[appearance.theme]!,
                onTap: () async {
                  final selection = await pickNevOption(
                    context,
                    title: strings.theme,
                    selected: appearance.theme,
                    options: [
                      for (final item in themes.entries)
                        (value: item.key, label: item.value),
                    ],
                  );
                  if (selection != null) await preferences.setTheme(selection);
                },
              ),
              const SizedBox(height: 14),
              NevSelector(
                key: const ValueKey('style-selector'),
                label: strings.visualStyle,
                value: styles[appearance.style]!,
                onTap: () async {
                  final selection = await pickNevOption(
                    context,
                    title: strings.visualStyle,
                    selected: appearance.style,
                    options: [
                      for (final item in styles.entries)
                        (value: item.key, label: item.value),
                    ],
                  );
                  if (selection != null) await preferences.setStyle(selection);
                },
              ),
              const SizedBox(height: 8),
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
              const Divider(height: 28),
              ListTile(
                key: const ValueKey('accent-selector'),
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      appearance.customAccent ?? appearance.accent.color,
                ),
                title: Text(strings.accent),
                subtitle: Text(
                  appearance.customAccent == null
                      ? accentName(strings, appearance.accent)
                      : strings.colorCustom,
                ),
                trailing: const NevIcon(NevIcons.chevronRight),
                onTap: () async {
                  final selection = await showNevOverlay<AccentSelection>(
                    context,
                    floatingCard: true,
                    builder: (_) => AccentPicker(appearance: appearance),
                  );
                  if (selection == null) return;
                  final custom = selection.custom;
                  if (custom == null) {
                    await preferences.setAccent(selection.preset);
                  } else {
                    await preferences.setCustomAccent(custom);
                  }
                },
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
            secondary: const NevIcon(NevIcons.vibrate, size: 21),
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
            leading: const NevIcon(NevIcons.shield),
            title: Text(strings.securityTitle),
            subtitle: Text(strings.securityDescription),
            trailing: const NevIcon(NevIcons.chevronRight),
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
